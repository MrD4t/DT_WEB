<?php

namespace App\Http\Controllers;

use App\Services\Zalo\ZaloBotClient;
use App\Services\Zalo\ZaloBotHandler;
use App\Services\Zalo\ZaloOtpStore;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ZaloWebhookController extends Controller
{
    public function __construct(
        private ZaloBotHandler $handler,
        private ZaloOtpStore $store,
    ) {}

    public function handle(Request $request): JsonResponse
    {
        if (! ZaloBotClient::isEnabled()) {
            return response()->json(['ok' => false, 'message' => 'Zalo Bot OTP extension is disabled.'], 404);
        }

        $expectedSecret = trim((string) config('services.zalo_bot.webhook_secret_token', ''));
        $incomingSecret = (string) $request->header('X-Bot-Api-Secret-Token', '');
        if ($expectedSecret !== '' && ! hash_equals($expectedSecret, $incomingSecret)) {
            return response()->json(['ok' => false, 'message' => 'Invalid X-Bot-Api-Secret-Token'], 403);
        }

        $events = ZaloBotClient::extractEvents($request->all());
        foreach ($events as $event) {
            $this->handler->handleEvent($event);
        }

        return response()->json(['ok' => true]);
    }

    public function health(): JsonResponse
    {
        $enabled = ZaloBotClient::isEnabled();

        return response()->json([
            'ok' => true,
            'enabled' => $enabled,
            'mode' => (string) config('services.zalo_bot.mode', 'polling'),
            'fallbackTestChatEnabled' => trim((string) config('services.zalo_bot.default_test_chat_id', '')) !== '',
            'stats' => $enabled ? $this->store->getStats() : null,
        ]);
    }
}
