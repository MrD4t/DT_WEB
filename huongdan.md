# Hướng dẫn cấu hình & vận hành Server Ubuntu (`DT_WEB` + Cloudflare Tunnel + Zalo Bot OTP)

Tài liệu tổng hợp toàn bộ cấu hình đang chạy trên máy chủ Ubuntu (`HP` — `192.168.137.168`), cách quản lý service tự khởi động, đổi project, cấu hình Cloudflare Tunnel, Zalo Bot OTP và đổi các loại key.

---

## 1. Tổng quan kiến trúc hiện tại

| Thành phần | Vị trí / Giá trị | Tự chạy khi mở máy |
| --- | --- | --- |
| **Máy chủ Ubuntu** | `dat@192.168.137.168` (`ssh ubuntu`) | — |
| **Mã nguồn dự án** | `/home/dat/www/DT_WEB` (GitHub: `https://github.com/D4tNguy3n/web.git`) | — |
| **Web Server (`web.service`)** | `/etc/systemd/system/web.service` → `0.0.0.0:8000` | `enabled` |
| **Database (`mysql.service`)** | MySQL `127.0.0.1:3306` (`dt_web_connect_api`, `dt_web_zalo_otp`) | `enabled` |
| **Cloudflare Tunnel (`cloudflared.service`)** | Tunnel `ubuntu-server` → `https://dt.thanhdat.fun` → `http://localhost:8000` | `enabled` |
| **Zalo Bot OTP** | Chế độ `webhook` → `https://dt.thanhdat.fun/api/zalo/webhook` | Tự chạy cùng `web.service` |

---

## 2. Bản đồ các file cấu hình quan trọng

| Muốn chỉnh gì | File / Nơi cập nhật | Lệnh áp dụng sau khi sửa |
| --- | --- | --- |
| **Biến môi trường app** (`APP_URL`, DB, Zalo Bot OTP, Mail...) | `/home/dat/www/DT_WEB/.env` | `cd ~/www/DT_WEB && php artisan config:clear && sudo systemctl restart web` |
| **Thư mục project / lệnh chạy / cổng server** | `/etc/systemd/system/web.service` | `sudo systemctl daemon-reload && sudo systemctl restart web` |
| **Trust HTTPS Proxy (Cloudflare)** | `/home/dat/www/DT_WEB/bootstrap/app.php` (`$middleware->trustProxies(at: '*');`) | `sudo systemctl restart web` |
| **Domain / Subdomain / Port public** | **Cloudflare Dashboard** → **Networking** → **Tunnels** → `ubuntu-server` → **Routes** | Bấm **Save** trên web (tự áp dụng ngay) |
| **Apache2** *(nếu dùng cổng `80` cho web tĩnh/PHP)* | `/etc/apache2/sites-available/www.conf` | `sudo systemctl reload apache2` |

---

## 3. Quản lý các dịch vụ (`systemd`)

Cả 3 dịch vụ `mysql`, `web`, `cloudflared` đều đã bật **`enabled`** để tự động khởi chạy ngay khi mở máy Ubuntu.

```bash
# Kiểm tra trạng thái cả 3 dịch vụ
systemctl status mysql web cloudflared

# Khởi động lại server web (sau khi sửa .env hoặc kéo code mới)
sudo systemctl restart web

# Dừng / bật server web
sudo systemctl stop web
sudo systemctl start web

# Xem log realtime
journalctl -u web -f
journalctl -u cloudflared -f
```

### Nội dung chuẩn của `/etc/systemd/system/web.service`

```ini
[Unit]
Description=DT_WEB Laravel Server
After=network-online.target mysql.service
Wants=network-online.target mysql.service
StartLimitIntervalSec=0

[Service]
Type=simple
User=dat
Group=www-data
WorkingDirectory=/home/dat/www/DT_WEB
ExecStart=/usr/bin/php artisan serve --host=0.0.0.0 --port=8000
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
```

### Đổi tên hoặc chỉnh sửa `/etc/systemd/system/web.service`

- **Đổi TÊN file service** (ví dụ `web.service` → `myapp.service`):
  ```bash
  sudo systemctl disable --now web.service
  sudo mv /etc/systemd/system/web.service /etc/systemd/system/myapp.service
  sudo systemctl daemon-reload
  sudo systemctl enable --now myapp.service
  systemctl status myapp.service
  ```

- **Đổi NỘI DUNG bên trong** (đổi `WorkingDirectory`, `ExecStart`, cổng...):
  ```bash
  sudo nano /etc/systemd/system/web.service
  # Lưu file: Ctrl+O -> Enter -> Ctrl+X
  sudo systemctl daemon-reload
  sudo systemctl restart web.service
  systemctl status web.service
  ```

> **Lưu ý:** Mỗi khi sửa hoặc đổi tên file trong `/etc/systemd/system/`, luôn chạy `sudo systemctl daemon-reload` trước khi `start`/`restart`.

---

## 4. Cấu hình Cloudflare Tunnel

- **Cloudflare Tunnel không gắn cố định vào thư mục**, mà chỉ forward theo **cổng (port)**.
- Hiện tại: `https://dt.thanhdat.fun` → `http://localhost:8000`.

### 4.1. Thêm domain / subdomain hoặc chạy nhiều project song song
Một Tunnel duy nhất có thể public nhiều project cùng lúc:
1. Chạy project thứ 2 ở một cổng khác (ví dụ `8001` hoặc `3000`).
2. Vào **Cloudflare Dashboard** → **Networking** → **Tunnels** → **`ubuntu-server`** → **Routes** → **Add route**:
   - **Subdomain:** ví dụ `app2`
   - **Domain:** `thanhdat.fun`
   - **Service URL:** `http://localhost:8001` *(nhớ ghi đủ `http://`)*

### 4.2. Đổi Cloudflare Tunnel Token
```bash
sudo cloudflared service uninstall
sudo cloudflared service install <TUNNEL_TOKEN_MOI>
systemctl status cloudflared
```

---

## 5. Đổi sang Project khác hoặc thêm Project tự chạy mới

### 5.1. Đổi `web.service` sang chạy project khác (thay `DT_WEB`)
1. Chuẩn bị code project mới (ví dụ `/home/dat/www/project-moi`), cài dependencies & build.
2. Mở file service:
   ```bash
   sudo nano /etc/systemd/system/web.service
   ```
3. Đổi `WorkingDirectory` và `ExecStart`:
   - **Laravel:** `/usr/bin/php artisan serve --host=0.0.0.0 --port=8000`
   - **Node.js / Next.js:** `/usr/bin/npm run start -- -p 8000` (hoặc `/usr/bin/node index.js`)
   - **Python (FastAPI):** `/home/dat/www/project-moi/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000`
4. Nạp lại cấu hình:
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl restart web
   ```
5. Nếu vẫn dùng cổng `8000` và domain `dt.thanhdat.fun` thì **không cần sửa Cloudflare**. Nếu đổi cổng, sửa **Service URL** trên Cloudflare Dashboard.

> **Lưu ý cho Laravel chạy sau Cloudflare HTTPS:** Luôn đặt `APP_URL=https://<domain>` trong `.env` và giữ `$middleware->trustProxies(at: '*');` trong `bootstrap/app.php` để CSS/JS tải bằng `https://` (không bị lỗi mixed-content).

### 5.2. Thêm project thứ 2 tự chạy song song khi mở máy
Tạo file `/etc/systemd/system/<ten-app>.service` theo mẫu mục 3 (đổi `WorkingDirectory` và cổng mới, ví dụ `8001`), sau đó chạy:
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now <ten-app>.service
```

---

## 6. Cấu hình Zalo Bot OTP

File cấu hình nằm tại `/home/dat/www/DT_WEB/.env` (lưu ý **lưu định dạng UTF-8** để không bị lỗi dấu tiếng Việt):

```dotenv
ZALO_BOT_OTP_ENABLED=true
ZALO_DB_CONNECTION=mysql
ZALO_DB_HOST=127.0.0.1
ZALO_DB_PORT=3306
ZALO_DB_DATABASE=dt_web_zalo_otp
ZALO_DB_USERNAME=dt_web
ZALO_DB_PASSWORD=<DB_PASSWORD>

ZALO_BOT_API_BASE=https://bot-api.zaloplatforms.com
ZALO_BOT_TOKEN=<ZALO_BOT_TOKEN>
ZALO_BRAND_NAME="Siêu thị DT — DT FOOD"
ZALO_BOT_DISPLAY_NAME="Bot OTP Siêu thị DT"

# Production HTTPS dùng webhook (không cần chạy zalo:poll)
ZALO_BOT_MODE=webhook
ZALO_AUTO_DELETE_WEBHOOK=false
ZALO_WEBHOOK_PUBLIC_URL=https://dt.thanhdat.fun/api/zalo/webhook
ZALO_WEBHOOK_SECRET_TOKEN=<WEBHOOK_SECRET>
```

### Các lệnh quản trị Zalo Bot OTP
```bash
cd ~/www/DT_WEB

# Tạo / cập nhật bảng DB riêng dt_web_zalo_otp
php artisan zalo:migrate

# Kiểm tra kết nối Bot (getMe)
php artisan zalo:me

# Đăng ký / xem / gỡ Webhook HTTPS
php artisan zalo:webhook set
php artisan zalo:webhook info
php artisan zalo:webhook delete

# Kiểm tra sức khỏe Bot qua HTTPS
curl -s https://dt.thanhdat.fun/api/zalo/health
```

---

## 7. Cập nhật code & chạy nhanh

### Trên Linux / Ubuntu
```bash
cd ~/www/DT_WEB
git pull

# Cài từ đầu và chạy (nếu mới clone)
./setup-and-run.sh

# Build lại giao diện và tự restart service (các lần sau)
./run.sh
```

### Trên Windows
- Cài từ đầu và chạy: nháy đúp `setup-and-run.bat`
- Build và chạy nhanh: nháy đúp `run.bat`

---

## 8. Đổi các loại Key & Bảo mật

### 8.1. Thiết lập / Đổi SSH Key (chạy trên Windows PowerShell)
```powershell
# Tạo SSH key mới
ssh-keygen -t ed25519 -C "it.ntdat@gmail.com"

# Copy public key lên Ubuntu
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh ubuntu "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

### 8.2. Đổi Laravel `APP_KEY`
```bash
cd ~/www/DT_WEB
php artisan key:generate --force
php artisan config:clear
sudo systemctl restart web
```

### 8.3. Đổi Zalo Bot Token / Webhook Secret
Sửa `ZALO_BOT_TOKEN` và/hoặc `ZALO_WEBHOOK_SECRET_TOKEN` trong `~/www/DT_WEB/.env`, rồi chạy:
```bash
cd ~/www/DT_WEB
php artisan config:clear
sudo systemctl restart web
php artisan zalo:webhook set
```

---

## 9. Lệnh tắt / khởi động lại máy Ubuntu

```bash
# Tắt máy ngay lập tức
sudo shutdown -h now

# Khởi động lại ngay (để kiểm tra tự chạy khi mở máy)
sudo reboot

# Hẹn giờ tắt máy sau 10 phút / hủy hẹn giờ
sudo shutdown -h +10
sudo shutdown -c
```

Từ xa qua SSH trên Windows PowerShell:
```powershell
ssh -t ubuntu "sudo shutdown -h now"
ssh -t ubuntu "sudo reboot"
```
