<?php

namespace App\Services\Zalo;

use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;

class ZaloBotClient
{
    public static function isEnabled(): bool
    {
        return (bool) config('services.zalo_bot.enabled', false)
            && trim((string) config('services.zalo_bot.token', '')) !== '';
    }

    public function getMe(): array
    {
        return $this->call('getMe');
    }

    public function sendMessage(string $chatId, string $text): array
    {
        return $this->call('sendMessage', [
            'chat_id' => $chatId,
            'text' => $text,
        ]);
    }

    public function sendChatAction(string $chatId, string $action = 'typing'): array
    {
        return $this->call('sendChatAction', [
            'chat_id' => $chatId,
            'action' => $action,
        ]);
    }

    public function getUpdates(int $timeoutSeconds = 30): array
    {
        return $this->call(
            'getUpdates',
            ['timeout' => (string) $timeoutSeconds],
            $timeoutSeconds + 12,
        );
    }

    public function setWebhook(string $url, string $secretToken): array
    {
        return $this->call('setWebhook', [
            'url' => $url,
            'secret_token' => $secretToken,
        ]);
    }

    public function deleteWebhook(): array
    {
        return $this->call('deleteWebhook');
    }

    public function getWebhookInfo(): array
    {
        return $this->call('getWebhookInfo');
    }

    /**
     * Chuẩn hóa phản hồi từ getUpdates hoặc payload Webhook thành danh sách sự kiện.
     *
     * @return array<int, array<string, mixed>>
     */
    public static function extractEvents(mixed $payloadOrResult): array
    {
        if (! is_array($payloadOrResult)) {
            return [];
        }

        if (array_is_list($payloadOrResult)) {
            return array_values(array_filter(
                $payloadOrResult,
                fn (mixed $item): bool => is_array($item) && (isset($item['event_name']) || isset($item['message']))
            ));
        }

        if (array_key_exists('result', $payloadOrResult) && $payloadOrResult['result'] !== null) {
            return self::extractEvents($payloadOrResult['result']);
        }

        if (is_string($payloadOrResult['event_name'] ?? null) || is_array($payloadOrResult['message'] ?? null)) {
            return [$payloadOrResult];
        }

        return [];
    }

    private function call(string $method, array $body = [], int $timeoutSeconds = 15): array
    {
        $token = trim((string) config('services.zalo_bot.token', ''));
        if ($token === '') {
            throw new ZaloBotApiException('Chưa cấu hình ZALO_BOT_TOKEN.');
        }

        $apiBase = rtrim((string) config('services.zalo_bot.api_base', 'https://bot-api.zaloplatforms.com'), '/');
        $url = "{$apiBase}/bot{$token}/{$method}";

        try {
            $response = Http::acceptJson()
                ->asJson()
                ->withoutRedirecting()
                ->connectTimeout(5)
                ->timeout($timeoutSeconds)
                ->post($url, $body);
        } catch (ConnectionException $e) {
            throw new ZaloBotApiException(
                "Lỗi kết nối Zalo Bot API ({$method}): ".$this->sanitize($e->getMessage(), $token)
            );
        }

        $payload = $response->json();
        if (! is_array($payload)) {
            throw new ZaloBotApiException(
                "Zalo Bot API ({$method}) trả về dữ liệu không phải JSON (HTTP {$response->status()}).",
                $response->status()
            );
        }

        if (! $response->successful() || ($payload['ok'] ?? null) === false) {
            $desc = (string) ($payload['description'] ?? $payload['message'] ?? "HTTP {$response->status()} khi gọi {$method}");
            throw new ZaloBotApiException(
                $this->sanitize($desc, $token),
                $response->status(),
                isset($payload['error_code']) ? (int) $payload['error_code'] : null
            );
        }

        return $payload;
    }

    private function sanitize(string $text, string $token): string
    {
        return $token !== '' ? str_replace($token, '***', $text) : $text;
    }
}
