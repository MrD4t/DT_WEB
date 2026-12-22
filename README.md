# DT WEB — Website bán hàng DT Group

Nhóm 1A dùng Laravel 12 và MySQL/MariaDB cho API, React 19, TypeScript, Vite và Tailwind CSS cho giao diện. Laravel phục vụ cả website và API trên cùng địa chỉ.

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
git clone https://github.com/VOVANNAM2812/DT_WEB.git
cd DT_WEB
```

Nếu đã clone, mở PowerShell trong `DT_WEB`. Nếu giao diện chưa có trên `main`, thực hiện bước sau khi nhóm đã đẩy nhánh tích hợp lên GitHub. Hãy lưu thay đổi của bạn trước khi chuyển nhánh.

```powershell
git fetch origin
git switch feat/connect-api
```

Khi nhánh đã có trên máy và theo dõi đúng nhánh từ GitHub, dùng `git pull --ff-only` để cập nhật. Sau khi nhóm gộp giao diện vào `main`, dùng trực tiếp `main`.

## 2. Cài thư viện PHP

Tại thư mục có file `artisan` và `composer.json`, chạy:

```powershell
composer install
```

Composer cài thư viện theo `composer.lock` và tạo thư mục `vendor`.

## 3. Tạo cấu hình môi trường

**Chỉ chạy hai lệnh sau khi cài lần đầu và chưa có file `.env`.** Mở PowerShell tại thư mục có file `artisan`.

```powershell
Copy-Item .env.example .env
php artisan key:generate
```

Nếu đã có `.env`, giữ nguyên file và `APP_KEY` hiện tại. Nếu `APP_KEY` còn trống, chỉ chạy `php artisan key:generate`. Khi cập nhật code, bỏ qua bước tạo file và tạo khóa.

Mở `.env` và kiểm tra các giá trị sau.

```dotenv
APP_NAME="DT Group"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://127.0.0.1:8000
```

Không đưa `.env`, mật khẩu hoặc khóa dịch vụ lên Git. Mỗi thành viên tự tạo `.env` từ `.env.example` trên máy của mình.

## 4. Tạo database và nhập dữ liệu mẫu

1. Bật **MySQL** trong XAMPP. Nếu dùng phpMyAdmin, bật thêm **Apache** và mở [phpMyAdmin](http://localhost/phpmyadmin).
2. Tạo database phát triển **trống**, ví dụ `dt_web_connect_api`, dùng bảng mã `utf8mb4`. Giữ riêng database cũ để đối chiếu.
3. Cấu hình các dòng tương ứng trong `.env`:

```dotenv
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=dt_web_connect_api
DB_USERNAME=root
DB_PASSWORD=

SESSION_DRIVER=file
CACHE_STORE=file
QUEUE_CONNECTION=sync
OTP_URL=
```

`DB_PASSWORD` chỉ để trống nếu tài khoản MySQL cục bộ chưa đặt mật khẩu. Điền cổng, tài khoản và mật khẩu đúng theo máy của bạn.

```powershell
php artisan config:clear
php artisan migrate --seed --seeder=CuaHangDemoSeeder
```

Trên database mới, kết quả gồm **14 bảng nghiệp vụ** và bảng `migrations`, 2 danh mục, 14 sản phẩm, 35 SKU, 149 ảnh, 3 khuyến mãi và 21 đơn thử. Trang khách hiển thị 34 SKU do có một sản phẩm ẩn. Giá và tồn kho thuộc `quy_cach`, ảnh thuộc `anh_quy_cach`. Tồn kho là số giả lập.

Schema dùng MySQL/MariaDB, không dùng SQLite cho migration nghiệp vụ. Migration mặc định Laravel được lưu tham khảo trong `database/reference/laravel-defaults`, không tự tạo thêm bảng users/cache/jobs. Không cần bật Apache nếu chỉ chạy website bằng `php artisan serve` và quản lý MySQL bằng công cụ khác.

Nếu đã import SQL hoặc có dữ liệu, không chạy chồng migration tạo bảng. Xem [hướng dẫn database và dữ liệu mẫu](database/README.md) để chọn cách cài phù hợp. Seeder có thể chạy lại, bỏ qua SKU đã có và không đặt lại giá/tồn kho đã sửa.

### Chọn bộ dữ liệu

Lệnh ở trên đã nạp đủ dữ liệu thử. Chỉ chạy `php artisan migrate --seed` sẽ nạp bộ nhỏ. Nếu đã có đủ bảng và muốn bổ sung bộ demo trên máy cá nhân, sao lưu trước rồi chạy `php artisan db:seed --class=CuaHangDemoSeeder`. Xem [nguồn giá, cách nâng cấp và tài khoản thử](database/SEED_DAY_DU.md).

## 5. Cài thư viện giao diện

```powershell
npm.cmd ci
```

Nếu npm 12 báo lỗi `EALLOWREMOTE` khi cài gói `xlsx` từ `cdn.sheetjs.com` (đã khai báo trong `package.json`), chạy lệnh dự phòng:

```powershell
npm.cmd ci --allow-remote=root
```

Giữ `package-lock.json` để các máy dùng cùng phiên bản.

## 6. Chạy dự án

Để xem và kiểm thử, chạy trong thư mục có file `artisan`.

```powershell
npm.cmd run build
php artisan serve --host=127.0.0.1 --port=8000
```

Trên Windows, có thể chạy trực tiếp file `run.bat` để tự động build giao diện, mở trình duyệt và khởi động server Laravel.

| Trang | Cách thử với dữ liệu mẫu |
| --- | --- |
| [Cửa hàng](http://127.0.0.1:8000/) | Mở sản phẩm, đổi quy cách, thêm vào giỏ và đặt COD. Có thể đặt khi chưa đăng nhập. |
| [Tra cứu đơn](http://127.0.0.1:8000/tra-cuu-don-hang) | Nhập mã `DTDEMO003` và số điện thoại `0000000003`. |
| [Quản trị](http://127.0.0.1:8000/admin/dang-nhap) | Dùng `admin` / `admin123` trên database demo mới. Có 3 đơn chờ xác nhận và 18 đơn ở các trạng thái còn lại. |

Tài khoản mẫu chỉ dành cho máy cá nhân. Khi để trống `OTP_URL`, dịch vụ OTP tắt và không gửi SMS. Muốn kiểm tra chức năng có OTP cần cấu hình dịch vụ của nhóm.

Trong **Quản lý kho → Nhập kho**, file Excel cung cấp hai cột `ma_quy_cach` và `so_luong_nhap`. Điền nhà cung cấp và đơn giá nhập từng SKU trước khi xác nhận. Tồn kho được ghi vào MySQL. Danh sách phiếu nhập hiện chỉ lưu theo phiên quản trị.

### Khi sửa React

Giữ Laravel chạy ở cửa sổ 1. Mở cửa sổ 2 tại cùng thư mục để Vite tự cập nhật giao diện khi lưu file.

```powershell
npm.cmd run dev
```

Luôn mở URL Laravel ở cổng 8000 để React gọi `/api/...` đúng phiên. Cổng 5173 dành cho Vite. Tránh mở `localhost/DT_WEB/public` vì router và API dùng đường dẫn từ gốc. Để quay về bản build, dừng Vite bằng `Ctrl+C`, kiểm tra `public/hot` đã biến mất, chạy `npm.cmd run build` rồi tải lại trang bằng `Ctrl+Shift+R`.

## Cập nhật sau khi lấy code mới

Lưu hoặc commit công việc của mình trước khi kéo code. Tại nhánh cần cập nhật:

```powershell
git pull --ff-only
composer install
npm.cmd ci
php artisan config:clear
php artisan migrate
npm.cmd run build
```

Kiểm tra tên database và sao lưu trước khi áp dụng migration mới. Không chạy `migrate:fresh` trên database đang dùng. Không cần nạp lại seed sau mỗi lần cập nhật. Kiểm tra TypeScript bằng `npx.cmd tsc --noEmit`.

## Lỗi thường gặp

| Lỗi | Cách xử lý |
| --- | --- |
| Không tìm thấy `vendor/autoload.php` | Chạy `composer install` trong thư mục dự án. |
| `No application encryption key has been specified` | Kiểm tra đã có `.env`; với bản cài mới, chạy `php artisan key:generate`. |
| Migration báo cần MySQL/MariaDB | Đặt `DB_CONNECTION=mysql` trong `.env`, tạo database MySQL riêng và chạy `php artisan config:clear`. |
| Thiếu bảng sessions/cache/jobs | Đặt session/cache về `file`, queue về `sync` như `.env.example`, rồi chạy `php artisan config:clear`. |
| MySQL báo `Connection refused` | Kiểm tra dịch vụ MySQL đã chạy và `DB_HOST`, `DB_PORT` đúng. |
| MySQL báo `Access denied` hoặc `Unknown database` | Kiểm tra tài khoản/mật khẩu và tên database trong `.env`. |
| Không tìm thấy Vite manifest, thiếu CSS hoặc vẫn thấy trang cũ | Kiểm tra nhánh bằng `git branch --show-current`, chạy `npm.cmd ci`, rồi `npm.cmd run dev` hoặc `npm.cmd run build`. |
| npm 12 báo `EALLOWREMOTE` khi cài `xlsx` | Chạy `npm.cmd ci --allow-remote=root` để cài gói từ `cdn.sheetjs.com` đã khai báo trong `package.json`. |
| PowerShell chặn `npm.ps1` | Dùng `npm.cmd` như các lệnh trong hướng dẫn này. |
| Vite báo phiên bản Node.js không phù hợp | Cài Node.js LTS đáp ứng yêu cầu, mở terminal mới rồi kiểm tra `node -v`. |

## Thư mục làm việc chính

| Thư mục | Nội dung |
| --- | --- |
| `routes/web.php`, `routes/catalog.php` | Đường dẫn Laravel và API. Đặt API trước route cuối trả giao diện React. |
| `resources/views/app.blade.php` | Nạp Vite và CSRF cho React |
| `resources/ts/pages`, `resources/ts/components`, `resources/css` | Trang khách, quản trị, thành phần và CSS |
| `resources/ts/services/api.ts`, `resources/ts/context/StoreContext.tsx` | Gọi API, đồng bộ phiên, giỏ hàng và dữ liệu cửa hàng |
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
