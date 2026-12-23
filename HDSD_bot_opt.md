# Hướng dẫn sử dụng phần mở rộng Zalo Bot OTP (`DT_WEB`)

Phần mở rộng **Zalo Bot OTP** được tích hợp trực tiếp trong **`DT_WEB`** (Laravel 12) theo chuẩn **[Zalo Bot Platform](https://bot.zaloplatforms.com/docs/)**, sử dụng **database MySQL riêng** (`dt_web_zalo_otp`, không ảnh hưởng 14 bảng nghiệp vụ chính của `DT_WEB`) và có thể **bật/tắt linh hoạt bằng 1 dòng trong `.env`**.

---

## 1. Bật / tắt phần mở rộng trong `.env`

Mở file [`DT_WEB/.env`](./.env):

```dotenv
# Bật (true) hoặc tắt hoàn toàn (false) phần mở rộng Zalo Bot OTP tích hợp sẵn
ZALO_BOT_OTP_ENABLED=true

# Kết nối MySQL riêng cho Zalo Bot OTP (độc lập với DB_DATABASE của DT_WEB)
ZALO_DB_CONNECTION=mysql
ZALO_DB_HOST=127.0.0.1
ZALO_DB_PORT=3306
ZALO_DB_DATABASE=dt_web_zalo_otp
ZALO_DB_USERNAME=root
ZALO_DB_PASSWORD=

# Thông tin Zalo Bot (lấy từ Zalo Bot Creator)
ZALO_BOT_API_BASE=https://bot-api.zaloplatforms.com
ZALO_BOT_TOKEN=dan_bot_token_cua_ban_vao_day
ZALO_BRAND_NAME="Siêu thị DT — DT FOOD"
ZALO_BOT_DISPLAY_NAME="Bot OTP Siêu thị DT"

# Chế độ nhận tin nhắn: polling (local) | webhook (production HTTPS)
ZALO_BOT_MODE=polling
ZALO_AUTO_DELETE_WEBHOOK=true
ZALO_POLL_TIMEOUT_SECONDS=30

# Webhook (chỉ dùng khi ZALO_BOT_MODE=webhook trên Production HTTPS)
ZALO_WEBHOOK_PUBLIC_URL=
ZALO_WEBHOOK_SECRET_TOKEN=dt_web_zalo_webhook_secret_2026

# Chat ID nhận OTP dự phòng cho SĐT chưa nhắn đăng ký (để trống khi lên Production)
ZALO_DEFAULT_TEST_CHAT_ID=9aa867b7aefe47a01eef

# Danh sách Chat ID / User ID quản trị được dùng lệnh "/" (ngăn cách bởi dấu phẩy)
ZALO_ADMIN_CHAT_IDS=9aa867b7aefe47a01eef

# Giới hạn & bảo mật OTP
ZALO_ALLOW_PHONE_REASSIGN=false
ZALO_OTP_TTL_SECONDS=300
ZALO_OTP_MAX_ATTEMPTS=5
ZALO_OTP_COOLDOWN_SECONDS=30
ZALO_OTP_MAX_SENDS_PER_10_MIN=10
```

> **Cơ chế bật/tắt:**
> - **`ZALO_BOT_OTP_ENABLED=true`**: `DT_WEB` tự gửi & xác nhận OTP qua Zalo Bot tích hợp sẵn; bật `/api/zalo/webhook`, `/api/zalo/health` và các lệnh `php artisan zalo:*`.
> - **`ZALO_BOT_OTP_ENABLED=false`**: Tắt hoàn toàn phần mở rộng (`run.bat` bỏ qua `zalo:poll`, Webhook trả `404`, `DT_WEB` quay về hành vi `OTP_URL` gốc).
> - Sau khi đổi `.env`, chạy `php artisan config:clear`.

---

## 2. Cách khởi chạy

### Cách 1: Chạy nhanh 1 click bằng `run.bat`
Nháy đúp [`DT_WEB/run.bat`](./run.bat) — script sẽ tự động:
1. Kiểm tra MySQL cổng `3306` (nếu chưa chạy sẽ tự khởi động MySQL XAMPP).
2. Build giao diện React (`npm.cmd run build`).
3. Nếu `ZALO_BOT_OTP_ENABLED=true`: tự chạy `php artisan zalo:migrate` (tạo DB MySQL riêng `dt_web_zalo_otp` và 5 bảng nếu chưa có) và mở cửa sổ `php artisan zalo:poll` (Bot sẽ tự gửi tin nhắn thông báo khởi động về Zalo Admin).
4. Khởi động `DT_WEB` tại `http://127.0.0.1:8000` (hỗ trợ cả truy cập LAN `0.0.0.0:8000`).

### Cách 2: Chạy thủ công bằng PowerShell tại `d:\www\DT_WEB`
```powershell
php artisan config:clear
php artisan zalo:migrate
```
Mở 2 cửa sổ PowerShell:
- **Cửa sổ 1 (Zalo Bot Polling):** `php artisan zalo:poll`
- **Cửa sổ 2 (Web Laravel):** `php artisan serve --host=0.0.0.0 --port=8000`

---

## 3. Hướng dẫn dành cho Người dùng (Khách hàng)

### Bước 1: Liên kết SĐT (chỉ làm 1 lần duy nhất)
1. Mở **Zalo**, tìm và mở khung chat với Bot (VD: **`Bot của Đạt nè`**).
2. **Nhắn trực tiếp số điện thoại 10 chữ số** của bạn (không cần nhớ lệnh `/`):
   - Ví dụ: `0908111222`, `0908 111 222`, `+84908111222`, hoặc câu tự nhiên `"Chào shop, số mình là 0908 111 222"`.
3. Bot xác nhận **"Đăng ký thành công!"** — từ các lần đăng nhập sau **không cần nhắn lại cho Bot nữa**.

### Bước 2: Đăng nhập trên `DT_WEB`
1. Mở trang đăng nhập: `http://127.0.0.1:8000/dang-nhap`.
2. Nhập SĐT 10 số → bấm **Nhận mã**.
3. Mở Zalo lấy mã **OTP 6 chữ số** *(hiệu lực 5 phút, gửi lại sau 30 giây, tối đa 5 lần nhập sai)* → nhập vào ô **Mã OTP** → bấm **Đăng nhập**.

### Các từ khóa hỗ trợ cho Người dùng *(nhắn tự nhiên, không dùng dấu `/`)*

| Tin nhắn gửi cho Bot | Chức năng |
| --- | --- |
| `0908111222` *(hoặc `/dangky 0908111222`)* | Tự động liên kết SĐT với Zalo cá nhân của khách |
| `/id` *(hoặc `id`, `chatid`, `kiểm tra`, `sđt`)* | Xem `Chat ID` của bạn và các SĐT đang liên kết với Zalo của bạn |
| `hủy` hoặc `hủy 0908111222` | Tự hủy liên kết SĐT khỏi Zalo của chính khách |
| `hướng dẫn` *(hoặc `/help`, `/start`, `hi`, `xin chào`)* | Xem hướng dẫn dành riêng cho khách hàng |
| `hỗ trợ` *(hoặc `liên hệ`, `cskh`)* | Xem Hotline (`0833 41 6868`), Email và địa chỉ CSKH |

> **Phân cấp `/help`:** Khách hàng gõ `/help` chỉ thấy hướng dẫn của khách hàng (ẩn hoàn toàn lệnh Admin) và không thể chạy các lệnh quản trị `/`.

---

## 4. Hướng dẫn dành cho Quản trị viên (Admin)

### 4.1. Lệnh chat quản trị trên Zalo *(chỉ `ZALO_ADMIN_CHAT_IDS` được dùng)*
Toàn bộ lệnh `/` hoạt động được ở **cả chat riêng lẫn trong Nhóm Zalo (`GROUP`)** — khi ở trong nhóm có thể gõ thẳng `/id` hoặc tag Bot `@Bot của Đạt nè /id`.

| Lệnh Admin | Chức năng |
| --- | --- |
| `/help` hoặc `/start` | Xem bảng lệnh quản trị đầy đủ (phân cấp riêng cho Admin) |
| `/id` hoặc `/chatid` | Lấy `Chat ID` cuộc trò chuyện hiện tại *(gõ trong Nhóm Zalo để lấy Group Chat ID)* |
| `/chats` hoặc `/nhom` | Xem danh sách các `Chat ID` cá nhân & nhóm đã tương tác với Bot |
| `/themsdt <SĐT>` *(hoặc `/gan`)* | Gán SĐT vào chính `Chat ID` hiện tại *(gõ ngay trong nhóm để OTP gửi vào nhóm)* |
| `/themsdt <SĐT> nhom <ghi chú>` | Gán SĐT vào nhóm hiện tại kèm lý do/ghi chú *(VD: `/themsdt 0908111222 nhom Nhóm CSKH`)* |
| `/themsdt <SĐT> <chat_id> [ghi chú]` | Gán SĐT vào một `chat_id` bất kỳ (cá nhân hoặc nhóm) kèm ghi chú |
| `/ds` hoặc `/list` | Xem toàn bộ danh sách SĐT đang liên kết kèm `[GROUP/PRIVATE]` và ghi chú |
| `/tim <từ khóa>` hoặc `/find <từ khóa>` | Tìm theo SĐT, tên Zalo, `chat_id` hoặc tên nhóm/ghi chú |
| `/huy <SĐT>` hoặc `/unlink <SĐT>` | Hủy liên kết 1 SĐT bất kỳ trong hệ thống *(hoặc `/huy` để hủy tại Chat ID hiện tại)* |
| `/testotp <SĐT>` | Gửi thử mã OTP cho 1 SĐT ngay từ khung chat Zalo |
| `/stats` hoặc `/thongke` | Xem thống kê SĐT, số chat/nhóm, phiên OTP còn hiệu lực, lượt gửi 24h |
| `/xoadata` hoặc `/clearall` hoặc `/resetdata` | Xóa sạch toàn bộ dữ liệu trong database `dt_web_zalo_otp` |

### 4.2. Hướng dẫn gán SĐT nhận OTP vào Nhóm Zalo (`GROUP`)
1. Thêm Bot vào **Nhóm Zalo** mong muốn.
2. Trong nhóm, Admin gõ `@Bot của Đạt nè /id` (hoặc `/id`) để kiểm tra `Group Chat ID`.
3. Gõ `@Bot của Đạt nè /themsdt 0908111222 nhom Nhóm CSKH` để gắn SĐT vào nhóm đó.
4. Gõ `@Bot của Đạt nè /testotp 0908111222` để kiểm tra OTP gửi thẳng vào nhóm.

### 4.3. Các lệnh Artisan quản trị trên Terminal (`d:\www\DT_WEB`)

| Lệnh Artisan | Mục đích |
| --- | --- |
| `php artisan zalo:migrate` | Tự tạo database MySQL riêng `dt_web_zalo_otp` và chạy migration 5 bảng |
| `php artisan zalo:poll` | Chạy tiến trình nhận tin nhắn Zalo (Long-Polling) & gửi thông báo khởi động cho Admin |
| `php artisan zalo:me` | Kiểm tra kết nối và thông tin Bot Zalo (`getMe`) |
| `php artisan zalo:webhook info` | Xem cấu hình Webhook hiện tại trên Zalo |
| `php artisan zalo:webhook set` | Đăng ký `ZALO_WEBHOOK_PUBLIC_URL` (HTTPS) cho Production |
| `php artisan zalo:webhook delete` | Xóa Webhook để quay lại chế độ `polling` trên Local |
| `php artisan zalo:clear-data` | Xóa toàn bộ dữ liệu trong 5 bảng của database `dt_web_zalo_otp` |

### 4.4. Endpoint tích hợp trong `DT_WEB`
- **Kiểm tra sức khỏe Bot**: `GET /api/zalo/health`
- **Webhook Zalo (Production HTTPS)**: `POST /api/zalo/webhook` (hoặc `POST /webhook/zalo`, đã miễn trừ CSRF và xác thực header `X-Bot-Api-Secret-Token`).

### 4.5. Triển khai Production với Webhook (HTTPS)
1. Đặt trong `.env`:
   ```dotenv
   ZALO_BOT_OTP_ENABLED=true
   ZALO_BOT_MODE=webhook
   ZALO_WEBHOOK_PUBLIC_URL=https://tenmien.vn/api/zalo/webhook
   ZALO_WEBHOOK_SECRET_TOKEN=chuoi_bi_mat_tu_8_den_256_ky_tu
   ZALO_DEFAULT_TEST_CHAT_ID=
   ```
2. Chạy:
   ```powershell
   php artisan config:clear
   php artisan zalo:migrate
   php artisan zalo:webhook set
   php artisan zalo:webhook info
   ```
   *(Khi chạy chế độ `webhook` trên Production, không cần chạy tiến trình nền `php artisan zalo:poll`).*
