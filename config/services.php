<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Mailgun, Postmark, AWS and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'postmark' => [
        'key' => env('POSTMARK_API_KEY'),
    ],

    'resend' => [
        'key' => env('RESEND_API_KEY'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    'otp' => [
        'url' => env('OTP_URL', 'https://besieuthidt.io.vn/sign-in'),
        'send_field' => env('OTP_SEND_SUCCESS_FIELD', 'success'),
        'verify_field' => env('OTP_VERIFY_SUCCESS_FIELD', 'success'),
        'test_mode' => filter_var(env('OTP_TEST_MODE', env('otp_test_mode', false)), FILTER_VALIDATE_BOOLEAN),
    ],

    'zalo_bot' => [
        'enabled' => filter_var(env('ZALO_BOT_OTP_ENABLED', false), FILTER_VALIDATE_BOOLEAN),
        'api_base' => rtrim((string) env('ZALO_BOT_API_BASE', 'https://bot-api.zaloplatforms.com'), '/'),
        'token' => trim((string) env('ZALO_BOT_TOKEN', '')),
        'brand_name' => trim((string) env('ZALO_BRAND_NAME', 'Siêu thị DT — DT FOOD')),
        'bot_display_name' => trim((string) env('ZALO_BOT_DISPLAY_NAME', 'Bot OTP Siêu thị DT')),
        'mode' => strtolower(trim((string) env('ZALO_BOT_MODE', 'polling'))),
        'auto_delete_webhook' => filter_var(env('ZALO_AUTO_DELETE_WEBHOOK', true), FILTER_VALIDATE_BOOLEAN),
        'poll_timeout_seconds' => max(1, (int) env('ZALO_POLL_TIMEOUT_SECONDS', 30)),
        'webhook_public_url' => trim((string) env('ZALO_WEBHOOK_PUBLIC_URL', '')),
        'webhook_secret_token' => trim((string) env('ZALO_WEBHOOK_SECRET_TOKEN', '')),
        'default_test_chat_id' => trim((string) env('ZALO_DEFAULT_TEST_CHAT_ID', '')),
        'admin_chat_ids' => array_values(array_filter(array_map(
            'trim',
            explode(',', (string) env('ZALO_ADMIN_CHAT_IDS', (string) env('ZALO_DEFAULT_TEST_CHAT_ID', '')))
        ))),
        'allow_phone_reassign' => filter_var(env('ZALO_ALLOW_PHONE_REASSIGN', false), FILTER_VALIDATE_BOOLEAN),
        'otp_secret' => trim((string) env('ZALO_OTP_SECRET', '')),
        'otp_ttl_seconds' => max(30, (int) env('ZALO_OTP_TTL_SECONDS', 300)),
        'otp_max_attempts' => max(1, (int) env('ZALO_OTP_MAX_ATTEMPTS', 5)),
        'otp_cooldown_seconds' => max(0, (int) env('ZALO_OTP_COOLDOWN_SECONDS', 30)),
        'otp_max_sends_per_10_min' => max(1, (int) env('ZALO_OTP_MAX_SENDS_PER_10_MIN', 10)),
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],

];
