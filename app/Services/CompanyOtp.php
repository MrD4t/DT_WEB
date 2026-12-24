<?php

namespace App\Services;

use App\Services\Zalo\ZaloBotClient;
use App\Services\Zalo\ZaloOtpService;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Validation\ValidationException;

class CompanyOtp
{
    public static function isTestMode(): bool
    {
        return (bool) config('services.otp.test_mode', false);
    }

    public static function isEnabled(?string $rawUrl = null): bool
    {
        if ($rawUrl === null && (ZaloBotClient::isEnabled() || self::isTestMode())) {
            return true;
        }

        $url = rtrim($rawUrl ?? (string) config('services.otp.url'), '/');
        if (str_starts_with($url, 'https://')) {
            return true;
        }

        return app()->environment(['local', 'testing']) && str_starts_with($url, 'http://');
    }

    public function send(string $phone): ?string
    {
        if (ZaloBotClient::isEnabled()) {
            $result = app(ZaloOtpService::class)->send($phone);

            return self::isTestMode() && isset($result['testOtp']) ? (string) $result['testOtp'] : null;
        }

        if (self::isTestMode()) {
            $code = (string) random_int(100_000, 999_999);
            Cache::put(
                $this->testOtpCacheKey($phone),
                hash_hmac('sha256', "{$phone}:{$code}", (string) config('app.key')),
                now()->addMinutes(5)
            );

            return $code;
        }

        $this->post('/create-otp', ['numberPhone' => $phone], 'send_field');

        return null;
    }

    public function verify(string $phone, string $code): void
    {
        if (ZaloBotClient::isEnabled()) {
            app(ZaloOtpService::class)->verify($phone, $code);

            return;
        }

        if (self::isTestMode()) {
            $cacheKey = $this->testOtpCacheKey($phone);
            $expected = Cache::get($cacheKey);
            $actual = hash_hmac('sha256', "{$phone}:{$code}", (string) config('app.key'));
            if (! is_string($expected) || ! hash_equals($expected, $actual)) {
                throw ValidationException::withMessages(['code' => 'Mã không đúng hoặc đã hết hạn.']);
            }
            Cache::forget($cacheKey);

            return;
        }

        $this->post('', ['numberPhone' => $phone, 'otp' => $code], 'verify_field');
    }

    private function testOtpCacheKey(string $phone): string
    {
        return 'company-otp-test:'.hash('sha256', $phone);
    }

    private function post(string $path, array $payload, string $field): void
    {
        $url = rtrim((string) config('services.otp.url'), '/');
        $unavailable = 'Dịch vụ OTP chưa sẵn sàng. Vui lòng thử lại sau.';
        abort_unless(self::isEnabled($url), 503, $unavailable);
        try {
            $response = Http::acceptJson()->withoutRedirecting()->connectTimeout(3)->timeout(8)
                ->post($url.$path, $payload);
        } catch (ConnectionException) {
            abort(503, $unavailable);
        }

        if ($response->status() === 429) {
            $retryMessage = trim((string) ($response->json('message') ?? $response->body()));
            abort(429, $retryMessage !== '' ? $retryMessage : 'Vui lòng đợi trước khi thử lại.');
        }

        $fieldName = (string) config("services.otp.$field", 'success');
        $body = $response->json();
        $hasSuccessField = is_array($body) && $fieldName !== '' && array_key_exists($fieldName, $body);
        $success = $hasSuccessField ? $body[$fieldName] : null;
        $hasErrorField = is_array($body) && ! empty($body['error']);

        if (
            in_array($response->status(), [400, 401, 422], true)
            || ($response->successful() && ($success === false || $hasErrorField))
        ) {
            throw ValidationException::withMessages($path === ''
                ? ['code' => 'Mã không đúng hoặc đã hết hạn.']
                : ['phone' => 'Không thể gửi OTP tới số điện thoại này.']);
        }

        if ($response->successful() && (! $hasSuccessField || $success === true)) {
            return;
        }

        $providerMessage = is_array($body) && is_string($body['message'] ?? null) && trim($body['message']) !== ''
            ? trim($body['message'])
            : $unavailable;
        abort(503, $providerMessage);
    }
}
