#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v php >/dev/null 2>&1; then
    echo "[LOI] Khong tim thay PHP trong PATH. Vui long cai PHP >= 8.2."
    exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
    echo "[LOI] Khong tim thay npm (Node.js) trong PATH."
    exit 1
fi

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

echo "[1/4] Kiem tra MySQL tai cong 3306..."
if ! port_listening 3306; then
    if command -v systemctl >/dev/null 2>&1; then
        echo "[INFO] MySQL chua chay - dang thu khoi dong dich vu mysql/mariadb..."
        sudo systemctl start mysql 2>/dev/null || sudo systemctl start mariadb 2>/dev/null || true
        MYSQL_READY=0
        for _ in $(seq 1 12); do
            sleep 1
            if port_listening 3306; then
                MYSQL_READY=1
                break
            fi
        done
        if [ "$MYSQL_READY" -eq 1 ]; then
            echo "[OK] MySQL da khoi dong thanh cong."
        else
            echo "[CANH BAO] MySQL chua san sang sau 12 giay. Hay kiem tra dich vu MySQL."
        fi
    else
        echo "[CANH BAO] MySQL cong 3306 chua bat. Hay bat MySQL truoc khi su dung."
    fi
else
    echo "[OK] MySQL dang chay tai cong 3306."
fi

echo
echo "[2/4] Dang build giao dien React (npm run build)..."
rm -f public/hot
npm run build

echo
echo "[3/4] Kiem tra phan mo rong Zalo Bot OTP trong .env..."
ZALO_POLL_PID=""
cleanup() {
    if [ -n "$ZALO_POLL_PID" ] && kill -0 "$ZALO_POLL_PID" 2>/dev/null; then
        kill "$ZALO_POLL_PID" 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

if [ -f .env ] && grep -qiE '^ZALO_BOT_OTP_ENABLED=true' .env; then
    echo "[INFO] ZALO_BOT_OTP_ENABLED=true - dang khoi tao DB MySQL rieng cho Zalo Bot (php artisan zalo:migrate)..."
    php artisan zalo:migrate
    if grep -qiE '^ZALO_BOT_MODE=webhook' .env; then
        echo "[INFO] Che do webhook - nhan su kien qua /api/zalo/webhook."
    else
        echo "[INFO] Dang chay nen php artisan zalo:poll..."
        php artisan zalo:poll &
        ZALO_POLL_PID=$!
    fi
else
    echo "[INFO] ZALO_BOT_OTP_ENABLED=false - bo qua Zalo Bot OTP."
fi

echo
if port_listening 8000; then
    echo "[THONG BAO] Da build xong! Cong 8000 dang co server chay san tai http://127.0.0.1:8000"
    if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet dt-web 2>/dev/null; then
        echo "[INFO] Phat hien systemd service dt-web - dang khoi dong lai de nap ban build moi..."
        sudo systemctl restart dt-web
        echo "[OK] Da khoi dong lai dt-web.service."
    fi
    exit 0
fi

echo "[4/4] Dang khoi dong Laravel server..."
echo "===================================================="
echo "  DT WEB (Local) : http://127.0.0.1:8000"
echo "  DT WEB (LAN)   : http://0.0.0.0:8000"
echo "  Dang nhap OTP  : http://127.0.0.1:8000/dang-nhap"
echo "  Nhan Ctrl+C de dung server."
echo "===================================================="
echo

php artisan serve --host=0.0.0.0 --port=8000
