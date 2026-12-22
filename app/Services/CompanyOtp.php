<?php

namespace App\Services;

use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;
use Illuminate\Validation\ValidationException;

class CompanyOtp
{
    public function send(string $phone): void
    {
        $this->post('/create-otp', ['numberPhone' => $phone]);
    }

    public function verify(string $phone, string $code): void
    {
        $this->post('', ['numberPhone' => $phone, 'otp' => $code]);
    }

    private function post(string $path, array $payload): void
    {
        $url = rtrim((string) config('services.otp.url'), '/');
        $unavailable = 'Dịch vụ OTP chưa sẵn sàng. Vui lòng thử lại sau.';
        abort_unless(str_starts_with($url, 'https://') && filter_var($url, FILTER_VALIDATE_URL), 503, $unavailable);
        try {
            $response = Http::acceptJson()->withoutRedirecting()->connectTimeout(3)->timeout(8)
                ->post($url.$path, $payload);
        } catch (ConnectionException) {
            abort(503, $unavailable);
        }

        abort_if($response->status() === 429, 429, 'Bạn đã thử quá nhiều lần. Vui lòng đợi trước khi thử lại.');
        $data = $response->object();
        $verify = $path === '';
        if (in_array($response->status(), $verify ? [400, 401, 422] : [400, 422], true)
            || ($response->ok() && ($data->success ?? null) === false)) {
            throw ValidationException::withMessages($verify
                ? ['code' => 'Mã không đúng hoặc đã hết hạn.']
                : ['phone' => 'Không thể gửi OTP tới số điện thoại này.']);
        }

        abort_unless($response->ok() && is_object($data) && ! isset($data->error), 503, $unavailable);
        if ($verify) {
            abort_unless(is_string($data->token ?? null) && trim($data->token) !== ''
                && is_object($data->user ?? null), 503, $unavailable);

            return;
        }

        abort_unless(is_string($data->message ?? null) && trim($data->message) !== ''
            && ($data->numberPhone ?? null) === $payload['numberPhone'], 503, $unavailable);
    }
}
