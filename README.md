# DT WEB — Website bán hàng DT Group

Dự án của Nhóm 1A sử dụng Laravel 12, PHP, React 19, TypeScript, MySQL và Vite. Giao diện lấy từ [Frontend_DT-store của nhóm](https://github.com/MrD4t/Frontend_DT-store), chạy cùng Laravel trên một địa chỉ.

## Cách ba phần kết nối trên nhánh feat/integration

Nhánh này đã chứa migration và seed của Nam từ `feat/database-seed`, API Laravel từ `feat/backend` ([PR #5](https://github.com/VOVANNAM2812/DT_WEB/pull/5)) và giao diện React của Đạt. Chỉ cần clone repo này một lần. [Chi tiết API và quy tắc tồn kho](FRONTEND_INTEGRATION.md).

1. Migration tạo 14 bảng nghiệp vụ. Seeder liên kết sản phẩm với quy cách theo SKU và ảnh theo từng quy cách. Giá và tồn kho nằm ở bảng `quy_cach`.
2. Laravel phục vụ `resources/views/store.blade.php`. Vite nạp `resources/frontend/main.tsx`. React gọi `GET /api/store` trong `context/StoreContext.tsx` để lấy dữ liệu từ `StoreSnapshot`.
3. Khi đặt hàng, React gửi mã quy cách và số lượng qua `POST /api/store/action` với action `checkout`, cookie phiên và CSRF token. `StoreController` gọi `StoreOrders` để tính tiền và ghi đơn vào MySQL. Khi quản trị xác nhận đơn, server mới trừ tồn.
4. Kiểm tra sau cài đặt bằng cách đổi quy cách, đặt COD, tra cứu bằng mã đơn và số điện thoại rồi kiểm tra đơn trong trang quản trị. OTP local hiển thị trên web, chưa gửi SMS.

Khi cập nhật giao diện từ repo Đạt, đối chiếu `src/` với `resources/frontend/` và giữ phần gọi API trong StoreContext. Khi cập nhật backend, merge `origin/feat/backend` vào nhánh tích hợp và kiểm tra các route API đứng trước route React. Chạy lại build và thử luồng đặt hàng sau mỗi lần ghép.

## Yêu cầu

- Git và Composer 2.
- PHP từ 8.2, có các extension Laravel yêu cầu và `pdo_mysql`.
- Node.js: khuyến nghị bản 24 LTS. Vite 7 yêu cầu Node.js 20.19+ hoặc 22.12+ thuộc nhánh được hỗ trợ.
- npm đi kèm Node.js.
- MySQL/MariaDB, có thể dùng bản đi kèm XAMPP.

Trên Windows có thể dùng PHP và MySQL/MariaDB của XAMPP. Các lệnh dưới đây dùng **PowerShell**.

```powershell
git --version
php -v
composer --version
node -v
npm.cmd --version
```

Nếu chưa nhận lệnh `php` và XAMPP nằm ở `C:\xampp`, thêm PHP vào PATH của cửa sổ PowerShell hiện tại:

```powershell
$env:Path = "C:\xampp\php;" + $env:Path
```

## 1. Clone dự án

Ví dụ lưu dự án tại `C:\xampp\htdocs\DT_WEB`:

```powershell
cd "C:\xampp\htdocs"
git clone --branch feat/integration https://github.com/VOVANNAM2812/DT_WEB.git
cd DT_WEB
```

Nếu đã clone, hãy lưu thay đổi, chạy `git fetch origin` rồi `git switch feat/integration` trong thư mục dự án. Không chạy lại `composer create-project` trong repo.

## 2. Cài thư viện PHP

Tại thư mục có file `artisan` và `composer.json`, chạy:

```powershell
composer install
```

Composer cài thư viện theo `composer.lock` và tạo thư mục `vendor`.

## 3. Tạo cấu hình môi trường

Trong lần cài đầu tiên:

```powershell
Copy-Item .env.example .env
php artisan key:generate
```

Nếu đã có `.env`, giữ cấu hình đang dùng; không chép đè hoặc tạo lại `APP_KEY` mỗi lần cập nhật code.

Mở `.env` và đặt:

```dotenv
APP_NAME="DT Group"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://127.0.0.1:8000
```

Không đưa `.env`, mật khẩu hoặc khóa dịch vụ lên Git. Mỗi thành viên tự tạo `.env` từ `.env.example` trên máy của mình.

## 4. Tạo database và nhập dữ liệu mẫu

1. Bật **MySQL** trong XAMPP. Nếu dùng phpMyAdmin, bật thêm **Apache** và mở [phpMyAdmin](http://localhost/phpmyadmin).
2. Tạo database phát triển **trống**, ví dụ `dt_web_quy_cach_dev`, dùng bảng mã `utf8mb4`. Nếu còn database 12 bảng cũ, giữ nguyên và tạo database mới cho nhánh này.
3. Cấu hình các dòng tương ứng trong `.env`:

```dotenv
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=dt_web_quy_cach_dev
DB_USERNAME=root
DB_PASSWORD=

SESSION_DRIVER=file
CACHE_STORE=file
QUEUE_CONNECTION=sync
```

`DB_PASSWORD` chỉ để trống nếu tài khoản MySQL cục bộ chưa đặt mật khẩu. Điền cổng, tài khoản và mật khẩu đúng theo máy của bạn.

```powershell
php artisan config:clear
php artisan migrate --seed
php artisan db:seed --class=FrontendDemoSeeder
```

Kết quả trên database mới: **14 bảng nghiệp vụ**, thêm bảng kỹ thuật `migrations` của Laravel; có **2 danh mục, 9 sản phẩm, 12 quy cách/SKU và 15 ảnh thật** để làm giao diện. Giá/tồn thuộc `quy_cach`, ảnh thuộc `anh_quy_cach`; mỗi sản phẩm có thể có nhiều lựa chọn quy cách. Tồn kho là số giả lập; giá theo bảng giá tháng 10/2026 của nhóm.

Schema dùng MySQL/MariaDB, không dùng SQLite cho migration nghiệp vụ. Migration mặc định Laravel được lưu tham khảo trong `database/reference/laravel-defaults`, không tự tạo thêm bảng users/cache/jobs. Không cần bật Apache nếu chỉ chạy website bằng `php artisan serve` và quản lý MySQL bằng công cụ khác.

Nếu đã import SQL hoặc có dữ liệu, không chạy chồng migration tạo bảng. Xem [hướng dẫn database và dữ liệu mẫu](database/README.md) để chọn cách cài phù hợp. Seeder có thể chạy lại, bỏ qua SKU đã có và không đặt lại giá/tồn kho đã sửa. `FrontendDemoSeeder` thêm 3 banner và tài khoản `admin` / `admin123` ở local/testing; mật khẩu được băm trên server.

## 5. Cài thư viện giao diện

```powershell
npm.cmd install
```

Lưu `package-lock.json` lên Git sau khi cài để các thành viên thống nhất phiên bản thư viện. Khi repo có file khóa này, có thể dùng `npm.cmd ci` để cài đúng các phiên bản đã khóa.

## 6. Chạy dự án

Mở **hai cửa sổ PowerShell**, đều tại thư mục dự án.

**Cửa sổ 1 — Laravel:**

```powershell
cd "C:\xampp\htdocs\DT_WEB"
php artisan serve
```

**Cửa sổ 2 — Vite:**

```powershell
cd "C:\xampp\htdocs\DT_WEB"
npm.cmd run dev
```

Mở **http://127.0.0.1:8000**. Trang bán hàng hiển thị 9 sản phẩm với 12 quy cách. Mở [quản trị](http://127.0.0.1:8000/admin/dang-nhap) bằng tài khoản mẫu ở bước 4. Giữ hai cửa sổ đang chạy; nhấn `Ctrl+C` trong từng cửa sổ để dừng.

Nếu Laravel chọn cổng khác, mở địa chỉ được in trong terminal. Địa chỉ Vite thường dùng cổng 5173 để phục vụ tài nguyên; địa chỉ website là địa chỉ Laravel.

Để chạy với tài nguyên đã build, thay bước chạy Vite bằng:

```powershell
npm.cmd run build
```

Build thành công thì chạy `php artisan serve`, không cần giữ `npm.cmd run dev`. Khi sửa CSS/JavaScript, chạy lại build hoặc quay về chế độ dev.

## Cập nhật sau khi lấy code mới

Lưu hoặc commit công việc của mình trước khi kéo code. Tại nhánh cần cập nhật:

```powershell
git pull
composer install
npm.cmd install
php artisan config:clear
```

Đối chiếu `.env.example` nếu có cấu hình mới và cập nhật `.env` thủ công. Chỉ chạy migration mới sau khi kiểm tra thay đổi database và thống nhất với người phụ trách backend.

## Lỗi thường gặp

| Lỗi | Cách xử lý |
| --- | --- |
| Không tìm thấy `vendor/autoload.php` | Chạy `composer install` trong thư mục dự án. |
| `No application encryption key has been specified` | Kiểm tra đã có `.env`; với bản cài mới, chạy `php artisan key:generate`. |
| Migration báo cần MySQL/MariaDB | Đặt `DB_CONNECTION=mysql` trong `.env`, tạo database MySQL riêng và chạy `php artisan config:clear`. |
| Thiếu bảng sessions/cache/jobs | Đặt session/cache về `file`, queue về `sync` như `.env.example`, rồi chạy `php artisan config:clear`. |
| MySQL báo `Connection refused` | Kiểm tra dịch vụ MySQL đã chạy và `DB_HOST`, `DB_PORT` đúng. |
| MySQL báo `Access denied` hoặc `Unknown database` | Kiểm tra tài khoản/mật khẩu và tên database trong `.env`. |
| Không tìm thấy Vite manifest hoặc thiếu CSS | Chạy `npm.cmd install`, rồi `npm.cmd run dev` hoặc `npm.cmd run build`. |
| PowerShell chặn `npm.ps1` | Dùng `npm.cmd` như các lệnh trong hướng dẫn này. |
| Vite báo phiên bản Node.js không phù hợp | Cài Node.js LTS đáp ứng yêu cầu, mở terminal mới rồi kiểm tra `node -v`. |

## Thư mục làm việc chính

| Thư mục | Nội dung |
| --- | --- |
| `routes/web.php` | Các đường dẫn web |
| `resources/views` | Giao diện Blade |
| `resources/frontend` | CSS và JavaScript được Vite xử lý |
| `app/Http/Controllers` | Controller xử lý yêu cầu |
| `app/Models` | Model làm việc với database |
| `database/migrations`, `database/seeders` | Thay đổi cấu trúc bảng và tạo dữ liệu mẫu |
| `public` | Tài nguyên công khai |
| `storage` | Log, cache và file do ứng dụng quản lý |

## Tài liệu tham khảo

- [Laravel 12 — Cài đặt](https://laravel.com/docs/12.x/installation)
- [Laravel 12 — Database](https://laravel.com/docs/12.x/database)
- [Laravel 12 — Vite](https://laravel.com/docs/12.x/vite)
- [Composer — Cài đặt trên Windows](https://getcomposer.org/doc/00-intro.md#installation-windows)
