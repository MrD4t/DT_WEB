# Database và dữ liệu mẫu GĐ2

Schema trên nhánh `feat/database-seed` gồm **14 bảng nghiệp vụ** theo thẻ database của [Docs nhóm](https://docs.google.com/document/d/1qAsl62RcupFgXCpwUV1aNNZLGEH0e0IVdXMdCzALXo4/edit?tab=t.d6yocqq2xhgz), đọc ngày 15/12/2026. Laravel thêm bảng kỹ thuật `migrations`.

## Cấu trúc và nguồn

- `schema/dt_web.sql`: DDL dùng chung cho migration và import SQL trên database trống.
- `migrations/2026_12_15_000001_create_dt_web_tables.php`: tạo 14 bảng theo thứ tự khóa ngoại; rollback theo thứ tự ngược.
- `data/san_pham_mau.json`: **2 danh mục, 9 sản phẩm, 12 quy cách/SKU, 15 dòng ảnh thật**.
- `seeders/SanPhamMauSeeder.php`: nạp dữ liệu bằng Query Builder, không phụ thuộc timestamp mặc định của Eloquent.
- `data/nguon_du_lieu.json`: nguồn giá và ảnh Drive cho từng SKU.
- `reference/docs_2026_12_15.sql`: bản SQL gốc đọc từ Docs để đối chiếu.
- `reference/legacy-12-tables/`: lưu nguyên SQL, migration và JSON mẫu cũ; không tự chạy.
- `reference/laravel-defaults/`: migration Laravel mặc định để tham khảo; không tự chạy.
- `examples/catalogue.sql`: truy vấn danh sách, lựa chọn quy cách, ảnh và điểm sao cho frontend.

Quan hệ chính: `danh_muc → san_pham → quy_cach → anh_quy_cach`. Tên/slug/nội dung thuộc sản phẩm; SKU, quy cách, giá, tồn thuộc `quy_cach`. Chi tiết đơn tham chiếu `ma_quy_cach`, lưu tên sản phẩm, tên quy cách và đơn giá lúc đặt. Không dùng `ma_san_pham` thay cho SKU được chọn trong giỏ/chi tiết đơn.

Ba sản phẩm KhaNest đường phèn, DTNest đường phèn và DTNest không đường có cả hũ lẻ và hộp quà. Giá/tồn/ảnh độc lập; chưa tự quy đổi hũ lẻ thành hộp.

## Cài đặt và nạp mẫu

Nhánh này **cài schema mới trên database phát triển trống**, không phải script chuyển đổi database 12 bảng đang có dữ liệu. Nếu còn dữ liệu cũ, giữ nguyên database đó và tạo database riêng, ví dụ `dt_web_quy_cach_dev`. Migration kiểm tra cả tên bảng cũ trước khi chạy và từ chối khi phát hiện schema có sẵn.

1. Bật MySQL/MariaDB trong XAMPP; tạo database trống với `utf8mb4`.
2. Đặt trong `.env` (tài khoản, mật khẩu và cổng theo máy):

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

3. Chạy tại thư mục dự án:

```powershell
php artisan config:clear
php artisan migrate --seed
php artisan migrate:status
```

Kết quả: **14 bảng nghiệp vụ + migrations**, có 2 danh mục, 9 sản phẩm, 12 quy cách, 15 ảnh. Các bảng khách, đánh giá, đơn, khuyến mại, banner, OTP và quản trị để trống; chưa tạo đánh giá hoặc tài khoản giả.

Nếu đã import đúng `schema/dt_web.sql` trực tiếp, chỉ chạy `php artisan db:seed --class=SanPhamMauSeeder`; không chạy chồng migration tạo bảng. Import trực tiếp không ghi lịch sử migration, nên máy mới ưu tiên cách migration.

## Chạy lại seeder

```powershell
php artisan db:seed --class=SanPhamMauSeeder
```

Seeder chỉ chạy ở `local/testing`. Sản phẩm có sẵn được nhận diện qua slug hoặc SKU; quy cách có SKU sẵn được giữ nguyên giá, tồn, tên và ảnh. Chạy lại không sinh bản ghi trùng hoặc đặt lại dữ liệu đã sửa. Nếu các SKU mẫu đã bị chuyển sang nhiều sản phẩm khác nhau, seeder báo lỗi để kiểm tra thủ công, không tự gom hoặc chuyển SKU. Chỉnh JSON rồi seed lại không ghi đè bản ghi đã có.

## Ảnh cho giao diện

Ảnh nằm trong `public/images/products/<sku>/`; `anh_quy_cach.duong_dan_anh` lưu đường dẫn tương đối. Lấy ảnh theo **quy cách được chọn**, sắp `thu_tu`, rồi `ma_anh` tăng dần; ảnh đầu là ảnh đại diện.

```blade
<img src="{{ asset($anh->duong_dan_anh) }}" alt="{{ $tenSanPham }}">
```

Không cần `storage:link` cho bộ ảnh này. Bộ ảnh Drive lớn hơn trong `public/images/products/drive-catalog/` vẫn được giữ; seeder chỉ dùng 15 ảnh đã đối chiếu SKU và nguồn.

## Trạng thái đơn và điểm điều chỉnh so với SQL nguồn

Dùng 7 trạng thái: `cho_xac_nhan`, `da_xac_nhan`, `dang_giao`, `hoan_tat`, `giao_that_bai`, `da_hoan_hang`, `da_huy`.

Bản Docs đã thêm Đã hoàn hàng nhưng còn CHECK cũ buộc hoàn kho ngay khi giao thất bại và chỉ cho hoàn kho ở Giao thất bại/Đã hủy. DDL triển khai sửa các ràng buộc để khớp luồng nhóm đã thống nhất:

- Giao thất bại cần thời điểm và lý do không rỗng; `hoan_kho_luc` còn NULL.
- Đã hoàn hàng cần thời điểm giao thất bại và thời điểm hoàn kho.
- `hoan_kho_luc` chỉ có ở Đã hoàn hàng hoặc Đã hủy (hủy sau xác nhận).
- Hoàn tất cần `thu_cod_luc`.

Các CHECK này bảo vệ dữ liệu trạng thái/thời điểm. Controller/Service đơn hàng vẫn phải kiểm soát chuyển trạng thái hợp lệ, khóa dữ liệu và trừ/hoàn tồn đúng một lần; migration/seeder chưa triển khai Service đó.

## Nguồn dữ liệu

- Giá bán lẻ gồm VAT từ [Bảng giá 10/26](https://drive.google.com/file/d/1JLoJGnLLFzuYln1guDENZpxL9Xf5Ga7T/view), trang 1–3. Đây là giá trong tài liệu tháng 10/2026.
- Ảnh từ [Drive sản phẩm của nhóm](https://drive.google.com/drive/folders/1-HT9hgrGdX5s8qeGghnytiZ43184UkYN); nguồn từng ảnh lưu theo SKU trong JSON.
- **Tồn kho là số giả lập phục vụ phát triển**, không phải tồn công ty.
- Thành phần/cách dùng để NULL khi chưa có nội dung duyệt. Không nạp đánh giá giả; điểm sao tính từ `AVG(danh_gia_san_pham.so_sao)` khi có dữ liệu thật.

## Kiểm tra

```powershell
php artisan test
```

Mặc định kiểm tra cấu trúc JSON, SKU/slug, quy cách, ảnh và nguồn; các test MySQL được bỏ qua để không đụng database cá nhân.

Để chạy test schema, chuẩn bị **database dùng riêng cho test** có tên bắt đầu `dt_web_test_`, cấp quyền trên đúng database đó và đặt:

```powershell
$env:DT_WEB_RUN_MYSQL_TESTS = "1"
$env:DB_CONNECTION = "mysql"
$env:DB_DATABASE = "dt_web_test_local"
# Đặt thêm DB_HOST, DB_PORT, DB_USERNAME, DB_PASSWORD đúng máy.
php artisan test --filter=DatabaseSchemaMySqlTest
```

Test MySQL sẽ xóa/tạo lại bảng trong database test đã chọn. Bộ kiểm tra gồm migrate/seed, seed lặp giữ dữ liệu sửa, khóa ngoại/SKU/giá/tồn, 7 trạng thái đơn, snapshot chi tiết đơn và rollback/giữ nguyên schema cũ.
