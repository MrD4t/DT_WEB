<?php

namespace App\Services\Zalo;

use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class ZaloOtpService
{
    public function __construct(
        private ZaloOtpStore $store,
        private ZaloBotClient $zalo,
    ) {}

    public function computeHmac(string $phone, string $code): string
    {
        $secret = trim((string) config('services.zalo_bot.otp_secret', ''));
        if ($secret === '') {
            $secret = (string) config('app.key', 'dt-web-zalo-otp-secret');
        }

        return hash_hmac('sha256', "{$phone}:{$code}", $secret);
    }

    /**
     * Sinh và gửi mã OTP 6 chữ số qua Zalo Bot cho số điện thoại.
     *
     * @return array{success:true, message:string, expiresIn:int, usedFallbackChat:bool}
     */
    public function send(string $phone, ?int $now = null, ?string $fixedCode = null): array
    {
        if (! ZaloBotClient::isEnabled()) {
            abort(503, 'Dịch vụ Zalo Bot OTP đang tắt.');
        }

        if (! ZaloPhoneNormalizer::isStrictVnPhone($phone)) {
            throw ValidationException::withMessages([
                'phone' => 'Số điện thoại phải gồm 10 chữ số và bắt đầu bằng số 0.',
            ]);
        }

        $now ??= time();
        $cooldownSeconds = max(0, (int) config('services.zalo_bot.otp_cooldown_seconds', 30));
        $maxSends10Min = max(1, (int) config('services.zalo_bot.otp_max_sends_per_10_min', 10));
        $ttlSeconds = max(30, (int) config('services.zalo_bot.otp_ttl_seconds', 300));

        $lastSentAt = $this->store->getLastSendTimestamp($phone);
        if ($lastSentAt !== null && $cooldownSeconds > 0 && ($now - $lastSentAt) < $cooldownSeconds) {
            $waitSeconds = $cooldownSeconds - ($now - $lastSentAt);
            abort(429, "Vui lòng đợi {$waitSeconds} giây trước khi yêu cầu gửi lại mã OTP.");
        }

        if ($this->store->countRecentSends($phone, $now - 600) >= $maxSends10Min) {
            abort(429, 'Bạn đã yêu cầu mã OTP quá nhiều lần. Vui lòng đợi 10 phút rồi thử lại.');
        }

        $link = $this->store->getPhoneLink($phone);
        $fallbackChatId = trim((string) config('services.zalo_bot.default_test_chat_id', ''));
        $targetChatId = $link ? (string) $link->chat_id : $fallbackChatId;
        $usedFallbackChat = ! $link && $fallbackChatId !== '';

        if ($targetChatId === '') {
            $botName = (string) config('services.zalo_bot.bot_display_name', 'Bot OTP Siêu thị DT');
            abort(
                503,
                "Số điện thoại {$phone} chưa liên kết với {$botName}. Vui lòng mở Zalo, nhắn số điện thoại {$phone} cho Bot để đăng ký rồi nhấn \"Nhận mã\" lại."
            );
        }

        $otpCode = $fixedCode ?? (string) random_int(100_000, 999_999);
        $otpHmac = $this->computeHmac($phone, $otpCode);
        $expiresAt = $now + $ttlSeconds;
        $ttlMinutes = max(1, (int) round($ttlSeconds / 60));

        $this->store->saveChallengeAndLogSend($phone, $otpHmac, $targetChatId, $now, $expiresAt);

        $brandName = (string) config('services.zalo_bot.brand_name', 'Siêu thị DT — DT FOOD');
        $lines = array_values(array_filter([
            "[{$brandName}]",
            "Mã xác thực OTP đăng nhập của bạn là: {$otpCode}",
            "Số điện thoại: {$phone}",
            $usedFallbackChat ? '(Chế độ Test/Dev — SĐT chưa liên kết trực tiếp)' : '',
            "Hiệu lực: {$ttlMinutes} phút. Tuyệt đối không chia sẻ mã này cho bất kỳ ai.",
        ], fn (string $line): bool => $line !== ''));

        try {
            $this->zalo->sendMessage($targetChatId, implode("\n", $lines));
            Log::info('[ZaloOTP] Đã gửi OTP', [
                'phone' => $phone,
                'chat_id' => $targetChatId,
                'mode' => $usedFallbackChat ? 'FALLBACK_DEFAULT' : 'LINKED_ZALO',
            ]);
        } catch (ZaloBotApiException $e) {
            $this->store->deleteChallenge($phone);
            Log::error('[ZaloOTP] Gửi OTP thất bại', ['phone' => $phone, 'error' => $e->getMessage()]);
            abort(503, 'Chưa gửi được OTP qua Zalo. Vui lòng thử lại sau.');
        }

        $result = [
            'success' => true,
            'message' => 'Đã gửi mã OTP qua Zalo.',
            'expiresIn' => $ttlSeconds,
            'usedFallbackChat' => $usedFallbackChat,
        ];

        if ((bool) config('services.otp.test_mode', false)) {
            $result['testOtp'] = $otpCode;
        }

        return $result;
    }

    /**
     * Xác nhận mã OTP 6 chữ số (dùng một lần, chống brute-force).
     */
    public function verify(string $phone, string $code, ?int $now = null): void
    {
        if (! ZaloBotClient::isEnabled()) {
            abort(503, 'Dịch vụ Zalo Bot OTP đang tắt.');
        }

        if (! ZaloPhoneNormalizer::isStrictVnPhone($phone) || ! preg_match('/^[0-9]{6}$/', $code)) {
            throw ValidationException::withMessages([
                'code' => 'Mã không đúng hoặc đã hết hạn.',
            ]);
        }

        $now ??= time();
        $maxAttempts = max(1, (int) config('services.zalo_bot.otp_max_attempts', 5));
        $challenge = $this->store->getChallenge($phone);

        if (
            ! $challenge
            || $challenge->verified_at !== null
            || (int) $challenge->expires_at <= $now
            || (int) $challenge->attempts >= $maxAttempts
        ) {
            throw ValidationException::withMessages([
                'code' => 'Mã không đúng hoặc đã hết hạn.',
            ]);
        }

        $this->store->incrementChallengeAttempt($phone);

        $expectedHmac = $this->computeHmac($phone, $code);
        if (! hash_equals((string) $challenge->otp_hmac, $expectedHmac)) {
            throw ValidationException::withMessages([
                'code' => 'Mã không đúng hoặc đã hết hạn.',
            ]);
        }

        if (! $this->store->markChallengeVerified($phone, $now)) {
            throw ValidationException::withMessages([
                'code' => 'Mã không đúng hoặc đã hết hạn.',
            ]);
        }
    }
}
