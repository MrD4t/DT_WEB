<?php

namespace Tests\Feature;

use App\Services\CompanyOtp;
use App\Services\Zalo\ZaloBotClient;
use App\Services\Zalo\ZaloBotHandler;
use App\Services\Zalo\ZaloOtpStore;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Http;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

class ZaloBotOtpExtensionTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        Http::preventStrayRequests();
        config([
            'database.connections.zalo_bot' => [
                'driver' => 'sqlite',
                'database' => ':memory:',
                'prefix' => '',
            ],
        ]);
        Artisan::call('migrate', [
            '--database' => 'zalo_bot',
            '--path' => 'database/migrations/zalo_bot',
        ]);
    }

    public function test_extension_can_be_toggled_off_and_on_via_env_flag(): void
    {
        config([
            'services.otp.url' => '',
            'services.zalo_bot.enabled' => false,
            'services.zalo_bot.token' => 'test_token_123',
        ]);

        $this->assertFalse(ZaloBotClient::isEnabled());
        $this->assertFalse(CompanyOtp::isEnabled());
        $this->postJson('/api/zalo/webhook', [])->assertNotFound();

        config(['services.zalo_bot.enabled' => true]);

        $this->assertTrue(ZaloBotClient::isEnabled());
        $this->assertTrue(CompanyOtp::isEnabled());
    }

    public function test_full_zalo_bot_otp_flow_and_role_split_inside_dt_web(): void
    {
        $sentMessages = [];
        Http::fake(function ($request) use (&$sentMessages) {
            if (str_ends_with($request->url(), '/sendMessage')) {
                $sentMessages[] = $request->data();
            }

            return Http::response(['ok' => true, 'result' => ['message_id' => 'm_'.count($sentMessages)]], 200);
        });

        config([
            'services.otp.url' => '',
            'services.zalo_bot.enabled' => true,
            'services.zalo_bot.token' => 'test_token_123',
            'services.zalo_bot.webhook_secret_token' => 'secret_token_999',
            'services.zalo_bot.admin_chat_ids' => ['admin_1'],
            'services.zalo_bot.default_test_chat_id' => '',
            'services.zalo_bot.otp_cooldown_seconds' => 30,
        ]);

        // 1. Webhook từ chối sai secret token
        $this->postJson('/api/zalo/webhook', [], ['X-Bot-Api-Secret-Token' => 'wrong'])->assertForbidden();

        // 2. Khách nhắn SĐT tự nhiên qua Webhook -> tự liên kết
        $this->postJson('/api/zalo/webhook', [
            'event_name' => 'message.text.received',
            'message' => [
                'message_id' => 'msg_user_1',
                'from' => ['id' => 'user_chat_1', 'display_name' => 'Khách A', 'is_bot' => false],
                'chat' => ['id' => 'user_chat_1', 'chat_type' => 'PRIVATE'],
                'text' => 'Chào shop số mình là 0908 111 222',
            ],
        ], ['X-Bot-Api-Secret-Token' => 'secret_token_999'])->assertOk();

        $store = app(ZaloOtpStore::class);
        $this->assertSame('user_chat_1', $store->getPhoneLink('0908111222')?->chat_id);

        // 3. CompanyOtp->send() gửi OTP trực tiếp qua ZaloBotClient
        $otp = app(CompanyOtp::class);
        $otp->send('0908111222');

        $otpMsg = collect($sentMessages)->last();
        $this->assertSame('user_chat_1', $otpMsg['chat_id']);
        $this->assertMatchesRegularExpression('/\b([0-9]{6})\b/', $otpMsg['text']);
        preg_match('/\b([0-9]{6})\b/', $otpMsg['text'], $match);
        $code = $match[1];

        // 4. CompanyOtp->verify() chấp nhận đúng mã và chặn dùng lại lần 2
        $otp->verify('0908111222', $code);
        try {
            $otp->verify('0908111222', $code);
            $this->fail('Expected ValidationException on OTP reuse');
        } catch (ValidationException) {
            $this->assertTrue(true);
        }

        // 5. Phân cấp /help & nhóm Zalo cho Admin
        $handler = app(ZaloBotHandler::class);
        $handler->handleEvent([
            'event_name' => 'message.text.received',
            'message' => [
                'message_id' => 'msg_user_help',
                'from' => ['id' => 'user_chat_1', 'display_name' => 'Khách A', 'is_bot' => false],
                'chat' => ['id' => 'user_chat_1', 'chat_type' => 'PRIVATE'],
                'text' => '/help',
            ],
        ]);
        $this->assertStringNotContainsString('/xoadata', (string) collect($sentMessages)->last()['text']);

        $handler->handleEvent([
            'event_name' => 'message.text.received',
            'message' => [
                'message_id' => 'msg_grp_add',
                'from' => ['id' => 'admin_1', 'display_name' => 'Admin', 'is_bot' => false],
                'chat' => ['id' => 'grp_cskh_1', 'chat_type' => 'GROUP'],
                'text' => '@Bot của Đạt nè /themsdt 0908999888 nhom Nhóm CSKH',
            ],
        ]);
        $grpLink = $store->getPhoneLink('0908999888');
        $this->assertSame('grp_cskh_1', $grpLink?->chat_id);
        $this->assertSame('GROUP', $grpLink?->chat_type);
        $this->assertSame('Nhóm CSKH', $grpLink?->note);
    }
}
