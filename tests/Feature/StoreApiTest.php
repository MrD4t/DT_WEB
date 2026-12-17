<?php

namespace Tests\Feature;

use Database\Seeders\FrontendDemoSeeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class StoreApiTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        if (getenv('DT_WEB_RUN_MYSQL_TESTS') !== '1') {
            $this->markTestSkipped('API integration tests need a separate dt_web_test_ database.');
        }
        if (config('database.default') !== 'mysql' || ! preg_match('/^dt_web_test_[a-z0-9_]+$/', config('database.connections.mysql.database'))) {
            throw new \RuntimeException('Chỉ chạy integration test trong database dt_web_test_ riêng.');
        }
        $this->artisan('migrate:fresh', ['--force' => true])->assertSuccessful();
        $this->seed(FrontendDemoSeeder::class);
    }

    private function action(string $action, array $payload = [])
    {
        return $this->postJson('/api/store/action', compact('action', 'payload'));
    }

    private function login(): void
    {
        $this->action('admin_login', ['username' => 'admin', 'password' => 'admin123'])->assertOk()->assertJsonPath('ok', true);
    }

    private function checkout(array $extra = [])
    {
        return $this->action('checkout', [...[
            'ten_nguoi_nhan' => 'Khách thử nghiệm', 'so_dien_thoai_nhan' => '0900000000',
            'dia_chi_giao' => 'Địa chỉ dùng để kiểm thử, Nha Trang',
            'cart' => [['ma_quy_cach' => 1, 'so_luong' => 2]],
        ], ...$extra]);
    }

    public function test_public_catalogue_hides_private_accounts_otp_and_other_orders(): void
    {
        $this->getJson('/api/store')->assertOk()->assertJsonCount(9, 'db.san_pham')
            ->assertJsonCount(12, 'db.quy_cach')->assertJsonCount(15, 'db.anh_quy_cach')
            ->assertJsonCount(3, 'db.banner')->assertJsonCount(0, 'db.quan_tri_vien')
            ->assertJsonCount(0, 'db.xac_thuc_otp')->assertJsonCount(0, 'db.khach_hang');
        $this->action('product_toggle', ['id' => 1])->assertUnauthorized();
        $this->action('admin_login', ['username' => 'admin', 'password' => 'wrong-password'])->assertUnprocessable();
        $this->login();
        $this->getJson('/api/store')->assertJsonPath('db.quan_tri_vien.0.mat_khau_bam', '');
    }

    public function test_checkout_recalculates_prices_does_not_deduct_stock_and_requires_code_plus_phone(): void
    {
        $stock = DB::table('quy_cach')->where('ma_quy_cach', 1)->value('so_luong_ton');
        $response = $this->checkout(['ma_khach_hang' => 999999, 'gia_ban' => 1, 'phi_giao_hang' => 0])->assertOk();
        $id = $response->json('order.ma_don_hang');
        $code = $response->json('order.ma_tra_cuu');
        $this->assertDatabaseHas('don_hang', ['ma_don_hang' => $id, 'ma_khach_hang' => null, 'phi_giao_hang' => 30000]);
        $this->assertDatabaseHas('chi_tiet_don_hang', ['ma_don_hang' => $id, 'don_gia_luc_dat' => 37000, 'so_luong' => 2]);
        $this->assertSame($stock, DB::table('quy_cach')->where('ma_quy_cach', 1)->value('so_luong_ton'));
        $this->flushSession();
        $this->getJson('/api/store')->assertJsonCount(0, 'db.don_hang');
        $this->action('lookup', ['code' => $code, 'phone' => '0900000001'])->assertNotFound();
        $this->action('lookup', ['code' => $code, 'phone' => '0900000000'])->assertOk()->assertJsonPath('order.ma_don_hang', $id);
        $this->getJson('/api/store')->assertJsonCount(1, 'db.don_hang');
    }

    public function test_server_applies_only_highest_active_discount_and_free_shipping_threshold(): void
    {
        foreach ([5, 10] as $discount) {
            $id = DB::table('khuyen_mai')->insertGetId(['ten_khuyen_mai' => 'Thử '.$discount, 'phan_tram_giam' => $discount,
                'ngay_bat_dau' => now()->subDay()->format('Y-m-d'), 'ngay_ket_thuc' => now()->addDay()->format('Y-m-d')], 'ma_khuyen_mai');
            DB::table('san_pham_khuyen_mai')->insert(['ma_san_pham' => 1, 'ma_khuyen_mai' => $id]);
        }
        $order = $this->checkout(['cart' => [['ma_quy_cach' => 1, 'so_luong' => 20]]])->assertOk();
        $this->assertDatabaseHas('chi_tiet_don_hang', ['ma_don_hang' => $order->json('order.ma_don_hang'), 'don_gia_luc_dat' => 33300]);
        $this->assertDatabaseHas('don_hang', ['ma_don_hang' => $order->json('order.ma_don_hang'), 'phi_giao_hang' => 0]);
    }

    public function test_confirm_retry_and_return_update_stock_exactly_once(): void
    {
        $stock = DB::table('quy_cach')->where('ma_quy_cach', 1)->value('so_luong_ton');
        $id = $this->checkout()->assertOk()->json('order.ma_don_hang');
        $this->login();
        $this->action('order_status', ['id' => $id, 'status' => 'da_xac_nhan'])->assertOk();
        $this->assertDatabaseHas('quy_cach', ['ma_quy_cach' => 1, 'so_luong_ton' => $stock - 2]);
        $this->action('order_status', ['id' => $id, 'status' => 'da_xac_nhan'])->assertUnprocessable();
        $this->action('order_status', ['id' => $id, 'status' => 'dang_giao'])->assertOk();
        $this->action('order_status', ['id' => $id, 'status' => 'giao_that_bai'])->assertUnprocessable();
        $this->action('order_status', ['id' => $id, 'status' => 'giao_that_bai', 'reason' => 'Hẹn giao lại'])->assertOk();
        $this->assertDatabaseHas('don_hang', ['ma_don_hang' => $id, 'hoan_kho_luc' => null]);
        $this->action('order_status', ['id' => $id, 'status' => 'da_huy'])->assertUnprocessable();
        $this->action('order_status', ['id' => $id, 'status' => 'dang_giao'])->assertOk();
        $this->assertDatabaseHas('quy_cach', ['ma_quy_cach' => 1, 'so_luong_ton' => $stock - 2]);
        $this->action('order_status', ['id' => $id, 'status' => 'giao_that_bai', 'reason' => 'Khách từ chối nhận'])->assertOk();
        $this->action('order_status', ['id' => $id, 'status' => 'da_hoan_hang'])->assertOk();
        $this->assertDatabaseHas('quy_cach', ['ma_quy_cach' => 1, 'so_luong_ton' => $stock]);
        $this->action('order_status', ['id' => $id, 'status' => 'da_hoan_hang'])->assertUnprocessable();
    }

    public function test_pending_cancel_keeps_stock_and_confirmed_cancel_restores_it(): void
    {
        $stock = DB::table('quy_cach')->where('ma_quy_cach', 1)->value('so_luong_ton');
        $id = $this->checkout()->assertOk()->json('order.ma_don_hang');
        $this->login();
        $this->action('order_status', ['id' => $id, 'status' => 'da_huy'])->assertOk();
        $this->assertDatabaseHas('quy_cach', ['ma_quy_cach' => 1, 'so_luong_ton' => $stock]);
        $id = $this->checkout()->assertOk()->json('order.ma_don_hang');
        $this->action('order_status', ['id' => $id, 'status' => 'da_xac_nhan'])->assertOk();
        $this->action('order_status', ['id' => $id, 'status' => 'da_huy'])->assertOk();
        $this->assertDatabaseHas('quy_cach', ['ma_quy_cach' => 1, 'so_luong_ton' => $stock]);
    }

    public function test_confirmation_is_atomic_if_one_variant_becomes_insufficient(): void
    {
        $stock = DB::table('quy_cach')->where('ma_quy_cach', 1)->value('so_luong_ton');
        $id = $this->checkout(['cart' => [['ma_quy_cach' => 1, 'so_luong' => 2], ['ma_quy_cach' => 2, 'so_luong' => 1]]])
            ->assertOk()->json('order.ma_don_hang');
        DB::table('quy_cach')->where('ma_quy_cach', 2)->update(['so_luong_ton' => 0]);
        $this->login();
        $this->action('order_status', ['id' => $id, 'status' => 'da_xac_nhan'])->assertUnprocessable();
        $this->assertDatabaseHas('quy_cach', ['ma_quy_cach' => 1, 'so_luong_ton' => $stock]);
        $this->assertDatabaseHas('don_hang', ['ma_don_hang' => $id, 'trang_thai' => 'cho_xac_nhan']);
    }

    public function test_real_otp_is_single_use_limited_and_does_not_leak_hmac(): void
    {
        config(['services.otp.send_field' => 'success', 'services.otp.verify_field' => 'success']);
        Http::fake(fn ($request) => Http::response([
            'success' => str_ends_with($request->url(), '/create-otp') || $request['otp'] === '123456',
        ]));
        $code = '123456';
        $phone = '0901111222';
        $this->action('otp_request', ['phone' => $phone])->assertOk()->assertJsonMissingPath('otpDemo');
        for ($i = 0; $i < 5; $i++) {
            $this->action('otp_verify', ['phone' => $phone, 'code' => '000000'])->assertUnprocessable();
        }
        $this->assertDatabaseHas('xac_thuc_otp', ['so_dien_thoai' => $phone, 'so_lan_thu' => 5]);
        $this->action('otp_verify', ['phone' => $phone, 'code' => $code])->assertUnprocessable();
        $phone = '0901111333';
        $this->action('otp_request', ['phone' => $phone])->assertOk()->assertJsonMissingPath('otpDemo');
        $this->action('otp_verify', ['phone' => $phone, 'code' => $code])->assertOk()->assertJsonCount(0, 'db.xac_thuc_otp');
        $this->action('otp_verify', ['phone' => $phone, 'code' => $code])->assertUnprocessable();
        $this->action('profile', ['ho_ten' => 'Khách thử OTP', 'email' => null, 'dia_chi' => 'Nha Trang'])->assertOk();
        $this->assertDatabaseHas('khach_hang', ['so_dien_thoai' => $phone, 'ho_ten' => 'Khách thử OTP']);
    }

    public function test_admin_catalogue_changes_are_persisted_and_variant_cannot_be_stolen(): void
    {
        $this->login();
        $payload = ['product' => ['ma_danh_muc' => 1, 'ten_san_pham' => 'Sản phẩm kiểm thử', 'slug' => 'san-pham-kiem-thu', 'hien_thi' => 1],
            'variants' => [['sku' => 'TEST-WEB', 'ten_quy_cach' => 'Hộp', 'thu_tu' => 0, 'gia_ban' => 100000,
                'so_luong_ton' => 5, 'hien_thi' => 1, 'imageUrls' => ['images/products/dt-ydp70/01.jpg']]],
            'promotionIds' => [], 'extraCategoryIds' => []];
        $result = $this->action('product_save', $payload)->assertOk();
        $id = $result->json('maSanPham');
        $this->assertDatabaseHas('san_pham', ['ma_san_pham' => $id, 'slug' => 'san-pham-kiem-thu']);
        $payload['product']['ma_san_pham'] = $id;
        $payload['product']['ten_san_pham'] = 'Không được lưu';
        $payload['variants'][0]['ma_quy_cach'] = 1;
        $this->action('product_save', $payload)->assertUnprocessable();
        $this->assertDatabaseHas('san_pham', ['ma_san_pham' => $id, 'ten_san_pham' => 'Sản phẩm kiểm thử']);
        $this->action('product_delete', ['id' => $id])->assertOk();
        $this->assertDatabaseMissing('quy_cach', ['sku' => 'TEST-WEB']);
    }
}
