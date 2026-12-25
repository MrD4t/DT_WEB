<?php

use App\Models\QuanTriVien;
use App\Services\AdminPassword;
use App\Services\Zalo\ZaloBotApiException;
use App\Services\Zalo\ZaloBotClient;
use App\Services\Zalo\ZaloBotHandler;
use App\Services\Zalo\ZaloOtpStore;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Validation\ValidationException;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('admin:reset-password {username}', function () {
    $admin = QuanTriVien::where('ten_dang_nhap', $this->argument('username'))->first();
    if (! $admin) {
        $this->error('Không tìm thấy quản trị viên.');

        return 1;
    }

    try {
        AdminPassword::replace($admin, [
            'password' => $this->secret('Mật khẩu mới', false),
            'password_confirmation' => $this->secret('Nhập lại mật khẩu mới', false),
        ]);
    } catch (ValidationException $e) {
        $this->error($e->getMessage());

        return 1;
    }

    $this->info('Đã đặt lại mật khẩu. Các phiên quản trị cũ đã hết hiệu lực.');

    return 0;
})->purpose('Đặt lại mật khẩu quản trị trên máy chủ');

Artisan::command('zalo:me', function (ZaloBotClient $zalo) {
    if (! ZaloBotClient::isEnabled()) {
        $this->warn('ZALO_BOT_OTP_ENABLED=false hoặc chưa có ZALO_BOT_TOKEN trong .env.');

        return 0;
    }

    $me = $zalo->getMe();
    $this->info('Thông tin Bot Zalo (getMe):');
    $this->line(json_encode($me, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT));

    return 0;
})->purpose('Kiểm tra kết nối và thông tin Bot Zalo');

Artisan::command('zalo:webhook {action=info : info | set | delete} {url?} {secret?}', function (ZaloBotClient $zalo) {
    if (! ZaloBotClient::isEnabled()) {
        $this->warn('ZALO_BOT_OTP_ENABLED=false hoặc chưa có ZALO_BOT_TOKEN trong .env.');

        return 0;
    }

    $action = strtolower((string) $this->argument('action'));
    if ($action === 'info') {
        $res = $zalo->getWebhookInfo();
        $this->line(json_encode($res, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT));

        return 0;
    }

    if ($action === 'delete') {
        $res = $zalo->deleteWebhook();
        $this->info('Đã xóa Webhook Zalo:');
        $this->line(json_encode($res, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT));

        return 0;
    }

    if ($action === 'set') {
        $url = (string) ($this->argument('url') ?: config('services.zalo_bot.webhook_public_url'));
        $secret = (string) ($this->argument('secret') ?: config('services.zalo_bot.webhook_secret_token'));
        if (! str_starts_with($url, 'https://')) {
            $this->error('URL Webhook phải bắt đầu bằng https:// (VD: https://tenmien.vn/api/zalo/webhook).');

            return 1;
        }
        if (strlen($secret) < 8 || strlen($secret) > 256) {
            $this->error('ZALO_WEBHOOK_SECRET_TOKEN phải dài từ 8 đến 256 ký tự.');

            return 1;
        }
        $res = $zalo->setWebhook($url, $secret);
        $this->info('Đã đăng ký Webhook Zalo thành công:');
        $this->line(json_encode($res, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT));

        return 0;
    }

    $this->error("Hành động không hợp lệ: {$action}. Chọn: info | set | delete");

    return 1;
})->purpose('Quản lý Webhook của Zalo Bot Platform');

Artisan::command('zalo:migrate', function () {
    $cfg = config('database.connections.zalo_bot');
    $driver = (string) ($cfg['driver'] ?? 'mysql');
    $dbName = (string) ($cfg['database'] ?? 'dt_web_zalo_otp');
    $host = (string) ($cfg['host'] ?? '127.0.0.1');
    $port = (string) ($cfg['port'] ?? '3306');

    if (in_array($driver, ['mysql', 'mariadb'], true) && preg_match('/^[A-Za-z0-9_]+$/', $dbName)) {
        $user = (string) ($cfg['username'] ?? 'root');
        $pass = (string) ($cfg['password'] ?? '');
        try {
            $pdo = new PDO("mysql:host={$host};port={$port};charset=utf8mb4", $user, $pass, [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            ]);
            $pdo->exec("CREATE DATABASE IF NOT EXISTS `{$dbName}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
            $this->info("Đã sẵn sàng database MySQL riêng: {$dbName}");
        } catch (Throwable $e) {
            $this->error("Không kết nối được MySQL tại {$host}:{$port} — hãy bật MySQL trong XAMPP trước.");
            $this->line('Chi tiết: '.$e->getMessage());

            return 1;
        }
    }

    Artisan::call('migrate', [
        '--database' => 'zalo_bot',
        '--path' => 'database/migrations/zalo_bot',
        '--force' => true,
    ]);
    $this->line(trim(Artisan::output()));

    return 0;
})->purpose('Tạo database MySQL riêng và chạy migration cho phần mở rộng Zalo Bot OTP');

Artisan::command('zalo:clear-data', function (ZaloOtpStore $store) {
    $summary = $store->clearAllData();
    $this->info('Đã xóa toàn bộ dữ liệu Zalo Bot OTP: '.json_encode($summary, JSON_UNESCAPED_UNICODE));

    return 0;
})->purpose('Xóa toàn bộ dữ liệu bảng Zalo Bot OTP trong MySQL');

Artisan::command('zalo:poll', function (ZaloBotClient $zalo, ZaloBotHandler $handler, ZaloOtpStore $store) {
    if (! ZaloBotClient::isEnabled()) {
        $this->warn('ZALO_BOT_OTP_ENABLED=false hoặc chưa cấu hình ZALO_BOT_TOKEN — không khởi chạy Zalo Polling.');

        return 0;
    }

    $timeout = max(1, (int) config('services.zalo_bot.poll_timeout_seconds', 30));
    $autoDelete = (bool) config('services.zalo_bot.auto_delete_webhook', true);
    $botName = (string) config('services.zalo_bot.bot_display_name', 'Bot OTP Siêu thị DT');

    try {
        $me = $zalo->getMe();
        if (! empty($me['result']['display_name'])) {
            $botName = (string) $me['result']['display_name'];
        }
        $this->info('[ZaloPolling] Đã kết nối Bot Zalo: '.json_encode($me['result'] ?? [], JSON_UNESCAPED_UNICODE));
    } catch (Throwable $e) {
        $this->error('[ZaloPolling] Kiểm tra getMe thất bại: '.$e->getMessage());
    }

    if ($autoDelete) {
        try {
            $zalo->deleteWebhook();
            $this->info('[ZaloPolling] Đã gọi deleteWebhook để bật chế độ getUpdates.');
        } catch (Throwable $e) {
            $this->comment('[ZaloPolling] deleteWebhook bỏ qua: '.$e->getMessage());
        }
    }

    $fallback = trim((string) config('services.zalo_bot.default_test_chat_id', ''));
    $brandName = (string) config('services.zalo_bot.brand_name', 'Siêu thị DT — DT FOOD');
    $dbName = (string) config('database.connections.zalo_bot.database', 'dt_web_zalo_otp');
    $adminChatIds = (array) config('services.zalo_bot.admin_chat_ids', []);

    $statsLine = '';
    try {
        $stats = $store->getStats();
        $statsLine = "- SĐT đã liên kết: {$stats['phoneLinks']} | Chat đã ghi nhận: {$stats['zaloChats']}";
    } catch (Throwable) {
        // Thử tự động tạo DB & bảng nếu MySQL đang chạy nhưng chưa migrate
        if (Artisan::call('zalo:migrate') === 0) {
            try {
                $stats = $store->getStats();
                $statsLine = "- SĐT đã liên kết: {$stats['phoneLinks']} | Chat đã ghi nhận: {$stats['zaloChats']}";
            } catch (Throwable $e) {
                $statsLine = '- Lỗi DB Zalo: '.$e->getMessage();
            }
        } else {
            $statsLine = '- Lưu ý: Không kết nối được MySQL (hãy bật MySQL trong XAMPP rồi chạy php artisan zalo:migrate).';
        }
    }

    if (count($adminChatIds) > 0) {
        $startupMsg = implode("\n", [
            "[{$brandName} — THÔNG BÁO HỆ THỐNG]",
            "Bot \"{$botName}\" đã khởi động và sẵn sàng nhận/gửi OTP!",
            '- Thời gian: '.now()->format('H:i:s d/m/Y'),
            '- Chế độ: POLLING (tích hợp trong DT_WEB)',
            "- Database Zalo riêng: {$dbName}",
            $statsLine,
            '- Fallback Chat ID: '.($fallback !== '' ? $fallback : '(Tắt)'),
            'Gõ /help để xem bảng lệnh quản trị.',
        ]);

        foreach ($adminChatIds as $adminChatId) {
            try {
                $zalo->sendMessage((string) $adminChatId, $startupMsg);
                $this->info("[ZaloPolling] Đã gửi thông báo khởi động tới Admin ({$adminChatId}).");
            } catch (Throwable $e) {
                $this->warn("[ZaloPolling] Không gửi được thông báo tới Admin ({$adminChatId}): {$e->getMessage()}");
            }
        }
    }

    $this->info("[ZaloPolling] Bắt đầu lắng nghe tin nhắn qua getUpdates (timeout={$timeout}s)...");
    $this->line('[ZaloPolling] Fallback Chat ID: '.($fallback !== '' ? $fallback : '(Tắt)'));

    $consecutiveErrors = 0;
    while (true) {
        try {
            $response = $zalo->getUpdates($timeout);
            $consecutiveErrors = 0;
            foreach (ZaloBotClient::extractEvents($response) as $event) {
                $evName = (string) ($event['event_name'] ?? 'unknown');
                $evChat = (string) ($event['message']['chat']['id'] ?? '?');
                $evFrom = (string) ($event['message']['from']['display_name'] ?? $event['message']['from']['id'] ?? '?');
                $evText = (string) ($event['message']['text'] ?? '');
                $this->line("[ZaloPolling] [{$evName}] chat={$evChat} from={$evFrom}: {$evText}");
                $handler->handleEvent($event);
            }
        } catch (ZaloBotApiException $e) {
            if ($e->isPollingTimeout()) {
                $consecutiveErrors = 0;
                continue;
            }
            $consecutiveErrors++;
            $sleepSec = min(15, 1 << min($consecutiveErrors - 1, 4));
            $this->error("[ZaloPolling] Lỗi getUpdates (thử lại sau {$sleepSec}s): {$e->getMessage()}");
            sleep($sleepSec);
        } catch (Throwable $e) {
            $consecutiveErrors++;
            $sleepSec = min(15, 1 << min($consecutiveErrors - 1, 4));
            $this->error("[ZaloPolling] Lỗi không mong đợi (thử lại sau {$sleepSec}s): {$e->getMessage()}");
            sleep($sleepSec);
        }
    }
})->purpose('Lắng nghe tin nhắn Zalo Bot qua Long-Polling (getUpdates) cho DT_WEB');

Artisan::command('db:import-backup {--database= : Tên database đích (mặc định theo .env)}', function () {
    $files = glob(database_path('backups/dt_web_connect_api_*.sql')) ?: [];
    if ($files === []) {
        $this->error('Không tìm thấy file backup nào trong database/backups/dt_web_connect_api_*.sql');

        return 1;
    }

    rsort($files, SORT_NATURAL);
    $file = $files[0];
    $this->info('Đang nạp backup: '.basename($file));

    $sql = file_get_contents($file);
    if ($sql === false) {
        $this->error('Không thể đọc file backup: '.$file);

        return 1;
    }

    // Chuyển cú pháp CHECK regexp_like của MySQL 8 sang REGEXP để tương thích cả MySQL 8 và MariaDB
    $sql = preg_replace("/regexp_like\(([^,]+),_utf8mb4('[^']*')\)/", '($1 REGEXP $2)', $sql);
    $sql = str_replace('utf8mb4_0900_ai_ci', 'utf8mb4_unicode_520_ci', $sql);

    $cfg = config('database.connections.mysql');
    $host = (string) ($cfg['host'] ?? '127.0.0.1');
    $port = (string) ($cfg['port'] ?? '3306');
    $db = (string) ($this->option('database') ?: ($cfg['database'] ?? 'dt_web_connect_api'));
    $user = (string) ($cfg['username'] ?? 'root');
    $pass = (string) ($cfg['password'] ?? '');

    if (! preg_match('/^[A-Za-z0-9_]+$/', $db)) {
        $this->error('Tên database không hợp lệ: '.$db);

        return 1;
    }

    $pdo = new PDO("mysql:host={$host};port={$port};dbname={$db};charset=utf8mb4", $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_EMULATE_PREPARES => true,
    ]);

    // Tách câu lệnh SQL theo dấu ; ở cuối dòng để chạy an toàn qua PDO
    $statement = '';
    foreach (preg_split('/\r\n|\r|\n/', $sql) as $line) {
        $trimmed = trim($line);
        if ($trimmed === '' || str_starts_with($trimmed, '--')) {
            continue;
        }
        $statement .= $line."
";
        if (str_ends_with($trimmed, ';')) {
            $pdo->exec($statement);
            $statement = '';
        }
    }
    if (trim($statement) !== '') {
        $pdo->exec($statement);
    }

    $sp = (int) $pdo->query('SELECT COUNT(*) FROM san_pham')->fetchColumn();
    $qc = (int) $pdo->query('SELECT COUNT(*) FROM quy_cach')->fetchColumn();
    $anh = (int) $pdo->query('SELECT COUNT(*) FROM anh_quy_cach')->fetchColumn();
    $this->info("Đã nạp thành công: {$sp} sản phẩm, {$qc} quy cách, {$anh} ảnh quy cách.");

    return 0;
})->purpose('Nạp bản backup SQL đầy đủ mới nhất (16 sản phẩm / 44 quy cách) vào database');
