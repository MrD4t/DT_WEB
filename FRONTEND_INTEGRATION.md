# Bản tích hợp frontend và database

Nhánh: `feat/integration`, kế thừa `feat/frontend` và `feat/database-seed`.

Frontend nhập từ [MrD4t/Frontend_DT-store](https://github.com/MrD4t/Frontend_DT-store) tại commit `bc1a16f7592254a32b082c6861523956bfa3cac3`. Giữ các trang, thành phần, CSS và ảnh của nhóm trong `resources/frontend` và `public/images`; thay StoreContext bằng kết nối API Laravel. Không sử dụng `public/database.json`, localStorage database hoặc workflow deploy của repo nguồn.

## Chạy tại máy

1. Bật MySQL/MariaDB XAMPP. Dùng database đã migrate theo nhánh seed, hoặc tạo database phát triển trống và chạy `php artisan migrate --seed` theo README.
2. `.env`: `DB_CONNECTION=mysql`, `DB_DATABASE=dt_web_quy_cach_dev`, `SESSION_DRIVER=file`, `CACHE_STORE=file`, `QUEUE_CONNECTION=sync`.
3. Chạy:

```powershell
composer install
npm.cmd install
php artisan config:clear
php artisan db:seed --class=FrontendDemoSeeder
npm.cmd run build
php artisan serve --host=127.0.0.1 --port=8000
```

Trang khách: http://127.0.0.1:8000

Quản trị: http://127.0.0.1:8000/admin/dang-nhap — tài khoản local `admin`, mật khẩu `admin123`. Seeder không thay mật khẩu nếu tài khoản đã tồn tại.

Có thể dùng `npm.cmd run dev` khi sửa giao diện; trang vẫn mở qua Laravel ở cổng 8000. Khi dùng bản build, chỉ cần MySQL và `php artisan serve`.

## Dữ liệu và API

- `GET /api/store`: danh mục, sản phẩm/quy cách/ảnh, banner, khuyến mại, đánh giá; tài khoản và đơn hàng được lọc theo phiên đăng nhập. Không trả hash mật khẩu hoặc HMAC OTP.
- `POST /api/store/action`: `{ action, payload }`, bảo vệ bằng session và CSRF token từ trang Blade. Quyền quản trị kiểm tra lại ở server cho mọi thao tác quản trị.
- Giá/ảnh/tồn thuộc quy cách được chọn. Giỏ chỉ lưu mã quy cách và số lượng trong localStorage; server tính lại giá, giảm giá hợp lệ và phí khi tạo đơn. Đơn/ảnh/sản phẩm/thay đổi tồn được lưu trong MySQL.
- Tạo đơn chưa trừ tồn; xác nhận trừ một lần. Giao thất bại chưa hoàn tồn; giao lại không trừ thêm. Nhận đủ hàng hoàn hoặc hủy sau xác nhận mới hoàn tồn. Từ chối trạng thái sai/lặp, khóa đơn và quy cách trong transaction.
- Tra cứu khách vãng lai cần cả mã đơn và SĐT nhận. Đơn khách đăng nhập chỉ gắn với danh tính xác thực từ phiên, không lấy `ma_khach_hang` do trình duyệt gửi.
- Đặt hàng dùng COD. Phí thử nghiệm giữ theo frontend: 30.000đ, miễn phí khi tiền hàng sau giảm từ 500.000đ; cấu hình tại `config/store.php`.
- OTP chỉ trình diễn ở local/testing: sinh ngẫu nhiên trên server, HMAC, hạn 5 phút, tối đa 5 lần thử và gửi lại sau 60 giây. Mã demo hiển thị trong UI, chưa gửi SMS; không có mã dùng chung 123456. Ở môi trường khác, yêu cầu gửi OTP bị từ chối cho tới khi tích hợp kênh SMS.
- Chức năng nhập kho cập nhật tồn trong MySQL. Phiếu nhập hiển thị được lưu trong phiên quản trị (file session), chưa có bảng lịch sử phiếu nhập riêng trong schema 14 bảng.
- Trang dữ liệu quản trị chỉ xem/xuất và làm mới; không nhập JSON để ghi đè toàn bộ database.

## Kiểm tra

`npm.cmd run build` kiểm tra TypeScript và build Vite. `php artisan test` chạy kiểm tra không cần MySQL; xem `database/README.md` để bật bộ kiểm thử MySQL với database riêng có tiền tố `dt_web_test_`.

`StoreApiTest` kiểm tra quyền truy cập, ẩn dữ liệu riêng tư, tạo/tra cứu đơn, tính giá và phí ở server, trừ/hoàn tồn, giao lại, thiếu tồn giữa lúc tạo và xác nhận, OTP và cập nhật sản phẩm/quy cách. Không dùng database phát triển để chạy test xóa/tạo bảng.
