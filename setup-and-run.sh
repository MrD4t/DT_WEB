#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

echo "============================================================"
echo "  DT WEB - 1-CLICK SETUP & RUN (LINUX - TU SAU CLONE)"
echo "============================================================"
echo

port_listening() {
    local port="$1"
    if command -v ss >/dev/null 2>&1; then
        ss -tln 2>/dev/null | grep -qE "[:.]${port}[[:space:]]"
    elif command -v lsof >/dev/null 2>&1; then
        lsof -iTCP:"$port" -sTCP:LISTEN -Pn >/dev/null 2>&1
    else
        (echo >/dev/tcp/127.0.0.1/"$port") >/dev/null 2>&1
    fi
}

check_mysql() {
    php -r '
        $e = [];
        foreach (@file(".env", FILE_IGNORE_NEW_LINES) ?: [] as $l) {
            $l = trim($l);
            if ($l === "" || $l[0] === "#") continue;
            $p = explode("=", $l, 2);
            if (count($p) === 2) $e[trim($p[0])] = trim($p[1], "\"'\'' ");
        }
        $h = $e["DB_HOST"] ?? "127.0.0.1";
        $pt = $e["DB_PORT"] ?? "3306";
        $u = $e["DB_USERNAME"] ?? "root";
        $pw = $e["DB_PASSWORD"] ?? "";
        try {
            new PDO("mysql:host={$h};port={$pt}", $u, $pw, [PDO::ATTR_TIMEOUT => 2]);
            exit(0);
        } catch (Throwable $x) {
            exit(1);
        }
    ' >/dev/null 2>&1
}

# ------------------------------------------------------------
# Buoc 0: Kiem tra moi truong (PHP, Composer, Node/npm)
# ------------------------------------------------------------
echo "[0/7] Kiem tra moi truong (PHP, Composer, Node/npm)..."
if ! command -v php >/dev/null 2>&1; then
    echo "[LOI] Khong tim thay PHP trong PATH. Vui long cai PHP >= 8.2."
    exit 1
fi
if ! command -v composer >/dev/null 2>&1; then
    echo "[LOI] Khong tim thay Composer trong PATH. Vui long cai Composer 2."
    exit 1
fi
if ! command -v npm >/dev/null 2>&1; then
    echo "[LOI] Khong tim thay npm (Node.js) trong PATH. Vui long cai Node.js LTS (20.19+ / 22.12+ / 24 LTS)."
    exit 1
fi
if ! php -r 'exit(extension_loaded("pdo_mysql") ? 0 : 1);'; then
    echo "[LOI] PHP chua bat extension pdo_mysql (cai php-mysql tren Ubuntu/Debian)."
    exit 1
fi
echo "      Moi truong hop le."
echo

mkdir -p bootstrap/cache storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs

# ------------------------------------------------------------
# Buoc 1: Cai dat thu vien PHP (vendor)
# ------------------------------------------------------------
echo "[1/7] Kiem tra thu vien PHP (vendor)..."
if [ ! -f vendor/autoload.php ]; then
    echo "      Dang chay composer install --no-interaction..."
    composer install --no-interaction
else
    echo "      Da co vendor/autoload.php - bo qua."
fi
echo

# ------------------------------------------------------------
# Buoc 2: Cai dat thu vien giao dien (node_modules)
# ------------------------------------------------------------
echo "[2/7] Kiem tra thu vien giao dien (node_modules)..."
if [ ! -d node_modules ]; then
    echo "      Dang chay npm ci..."
    npm ci || npm ci --allow-remote=root
else
    echo "      Da co node_modules - bo qua."
fi
echo

# ------------------------------------------------------------
# Buoc 3: Tao .env, thu muc cache/storage va sinh APP_KEY
# ------------------------------------------------------------
echo "[3/7] Cau hinh .env, thu muc cache va APP_KEY..."
if [ ! -f .env ]; then
    cp .env.example .env
    echo "      Da tao file .env tu .env.example."
else
    echo "      Da co file .env - giu nguyen."
fi

php artisan package:discover --ansi

if ! php -r '$c = @file_get_contents(".env"); exit(preg_match("/^APP_KEY=\S+/m", (string)$c) ? 0 : 1);'; then
    echo "      APP_KEY dang trong - dang sinh khoa moi..."
    php artisan key:generate --ansi
else
    echo "      APP_KEY da ton tai - giu nguyen."
fi

php artisan config:clear
echo

# ------------------------------------------------------------
# Buoc 4: Kiem tra va khoi dong MySQL
# ------------------------------------------------------------
echo "[4/7] Kiem tra va khoi dong MySQL..."
if ! check_mysql; then
    if command -v systemctl >/dev/null 2>&1; then
        echo "      MySQL chua ket noi duoc - dang thu khoi dong dich vu mysql/mariadb..."
        sudo systemctl start mysql 2>/dev/null || sudo systemctl start mariadb 2>/dev/null || true
        MYSQL_READY=0
        for _ in $(seq 1 15); do
            sleep 1
            if check_mysql; then
                MYSQL_READY=1
                break
            fi
        done
        if [ "$MYSQL_READY" -eq 0 ]; then
            echo "[LOI] Khong ket noi duoc MySQL theo thong tin DB_* trong .env sau 15 giay."
            echo "      Hay kiem tra dich vu MySQL va DB_USERNAME/DB_PASSWORD trong .env."
            exit 1
        fi
        echo "      MySQL da san sang."
    else
        echo "[LOI] Khong ket noi duoc MySQL. Hay bat MySQL/MariaDB va kiem tra .env."
        exit 1
    fi
else
    echo "      MySQL dang hoat dong."
fi
echo

# ------------------------------------------------------------
# Buoc 5: Tao database, chay migration va nap du lieu mau
# ------------------------------------------------------------
echo "[5/7] Tao database va cap nhat du lieu..."
TABLE_COUNT=$(php -r '
    $e = [];
    foreach (@file(".env", FILE_IGNORE_NEW_LINES) ?: [] as $l) {
        $l = trim($l);
        if ($l === "" || $l[0] === "#") continue;
        $p = explode("=", $l, 2);
        if (count($p) === 2) $e[trim($p[0])] = trim($p[1], "\"'\'' ");
    }
    $h = $e["DB_HOST"] ?? "127.0.0.1";
    $pt = $e["DB_PORT"] ?? "3306";
    $db = preg_replace("/[^a-zA-Z0-9_]/", "", $e["DB_DATABASE"] ?? "dt_web_connect_api");
    $u = $e["DB_USERNAME"] ?? "root";
    $pw = $e["DB_PASSWORD"] ?? "";
    $pdo = new PDO("mysql:host={$h};port={$pt}", $u, $pw);
    $pdo->exec("CREATE DATABASE IF NOT EXISTS `{$db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    echo count($pdo->query("SHOW TABLES FROM `{$db}`")->fetchAll(PDO::FETCH_COLUMN));
')

if [ "$TABLE_COUNT" = "0" ]; then
    if ls database/backups/dt_web_connect_api_*.sql >/dev/null 2>&1; then
        echo "      Database dang trong - dang nap backup day du (44 quy cach san pham)..."
        php artisan db:import-backup
        php artisan migrate --force
    else
        echo "      Database dang trong - dang chay migrate va nap du lieu demo (CuaHangDemoSeeder)..."
        php artisan migrate --seed --seeder=CuaHangDemoSeeder --force
    fi
else
    echo "      Database da co ${TABLE_COUNT} bang - chi chay migrate bo sung (giu nguyen du lieu)..."
    php artisan migrate --force
fi

ZALO_POLL_PID=""
cleanup() {
    if [ -n "$ZALO_POLL_PID" ] && kill -0 "$ZALO_POLL_PID" 2>/dev/null; then
        kill "$ZALO_POLL_PID" 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

if grep -qiE '^ZALO_BOT_OTP_ENABLED=true' .env; then
    echo "      ZALO_BOT_OTP_ENABLED=true - dang chay php artisan zalo:migrate..."
    php artisan zalo:migrate
fi
echo

# ------------------------------------------------------------
# Buoc 6: Build giao dien React (Vite)
# ------------------------------------------------------------
echo "[6/7] Dang build giao dien React (npm run build)..."
if [ -f public/hot ]; then
    rm -f public/hot
    echo "      Da xoa file public/hot cu (tranh tro ve Vite dev server)."
fi
npm run build
echo

# ------------------------------------------------------------
# Buoc 7: Khoi dong Laravel server
# ------------------------------------------------------------
echo "[7/7] Khoi dong Laravel server..."
if port_listening 8000; then
    echo "[THONG BAO] Cong 8000 dang co server chay san tai http://127.0.0.1:8000"
    if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet dt-web 2>/dev/null; then
        echo "[INFO] Phat hien systemd service dt-web - dang khoi dong lai..."
        sudo systemctl restart dt-web
        echo "[OK] Da khoi dong lai dt-web.service."
    fi
    exit 0
fi

if grep -qiE '^ZALO_BOT_OTP_ENABLED=true' .env && ! grep -qiE '^ZALO_BOT_MODE=webhook' .env; then
    echo "[INFO] Dang chay nen php artisan zalo:poll..."
    php artisan zalo:poll &
    ZALO_POLL_PID=$!
fi

echo "============================================================"
echo "  Cua hang:   http://127.0.0.1:8000/"
echo "  Tra cuu:    http://127.0.0.1:8000/tra-cuu-don-hang"
echo "              (Ma don: DTDEMO003 | SDT: 0000000003)"
echo "  Quan tri:   http://127.0.0.1:8000/admin/dang-nhap"
echo "              (admin / admin123 hoac demo_nhanvien / DemoLocal!2026)"
echo "  Nhan Ctrl+C de dung server."
echo "============================================================"
echo

php artisan serve --host=0.0.0.0 --port=8000
