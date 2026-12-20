<?php

namespace Tests\Feature;

class ReactIntegrationTest extends StoreTestCase
{
    public function test_import_requires_a_unit_cost_and_preserves_the_selling_price(): void
    {
        $this->login();
        $variant = $this->getJson('/api/store')->json('db.quy_cach.0');
        $item = ['ma_quy_cach' => $variant['ma_quy_cach'], 'so_luong_nhap' => 2];
        $payload = ['nha_cung_cap' => 'Nhà cung cấp kiểm thử', 'items' => [$item]];
        $this->action('stock_import', $payload)->assertUnprocessable()->assertJsonValidationErrors('items.0.don_gia_nhap');
        $payload['items'][0]['don_gia_nhap'] = 12000;
        $this->action('stock_import', $payload)->assertOk()->assertJsonPath('receipt.tong_gia_tri', 24000)
            ->assertJsonPath('receipt.nha_cung_cap', $payload['nha_cung_cap']);
        $this->assertDatabaseHas('quy_cach', [
            'ma_quy_cach' => $variant['ma_quy_cach'],
            'so_luong_ton' => $variant['so_luong_ton'] + 2,
            'gia_ban' => $variant['gia_ban'],
        ]);
    }

    public function test_local_otp_setting_is_exposed_as_a_flag_and_guest_checkout_still_works(): void
    {
        config(['services.otp.url' => '']);
        $this->getJson('/api/store')->assertOk()->assertJsonPath('settings.otpEnabled', false);
        $this->postJson('/api/don-hang', $this->payload())->assertOk()->assertJsonPath('ok', true);
        config(['services.otp.url' => 'https://otp.invalid/sign-in']);
        $this->getJson('/api/store')->assertOk()->assertJsonPath('settings.otpEnabled', true)
            ->assertDontSee('otp.invalid');
    }

    public function test_deep_links_return_react_while_api_requests_return_json(): void
    {
        $this->withoutVite();
        foreach (['/', '/san-pham', '/thanh-toan', '/tra-cuu-don-hang', '/admin/dang-nhap',
            '/admin/khuyen-mai', '/admin/khach-hang', '/admin/don-hang/1'] as $path) {
            $this->get($path)->assertOk()->assertViewIs('app')->assertSee('id="root"', false);
        }
        $this->getJson('/api/unknown')->assertNotFound();
        $this->getJson('/api/san-pham')->assertOk()->assertJsonStructure(['data']);
        $this->getJson('/api/admin/khach-hang')->assertUnauthorized();
        $this->getJson('/api/admin/khuyen-mai')->assertUnauthorized();
        $this->login();
        $this->getJson('/api/admin/khach-hang')->assertOk();
        $this->getJson('/api/admin/khuyen-mai')->assertOk();
    }

    public function test_store_product_form_keeps_prices_and_discounts_per_variant(): void
    {
        $this->login();
        $catalog = $this->getJson('/api/store')->json('db');
        $product = collect($catalog['san_pham'])->firstWhere('ma_san_pham', collect($catalog['quy_cach'])->firstWhere('sku', 'DT-YDP70')['ma_san_pham']);
        $promotion = $this->postJson('/api/admin/khuyen-mai', [
            'ten_khuyen_mai' => 'Hũ lẻ', 'phan_tram_giam' => 20,
            'ngay_bat_dau' => today()->subDay()->toDateString(), 'ngay_ket_thuc' => today()->addDay()->toDateString(),
        ])->assertCreated()->json('ma_khuyen_mai');
        $variants = collect($catalog['quy_cach'])->where('ma_san_pham', $product['ma_san_pham'])
            ->map(function ($sku) use ($catalog, $promotion) {
                $sku['imageUrls'] = collect($catalog['anh_quy_cach'])->where('ma_quy_cach', $sku['ma_quy_cach'])->pluck('duong_dan_anh')->all();
                $sku['promoIds'] = $sku['sku'] === 'DT-YDP70' ? [$promotion] : [];

                return $sku;
            })->values()->all();
        $result = $this->action('product_save', compact('product', 'variants') + ['promotionIds' => [], 'extraCategoryIds' => []]);
        $prices = collect($result->assertOk()->json('db.quy_cach'))->keyBy('sku');
        $this->assertSame(36000, $prices['DT-YDP70']['gia_sau_giam']);
        $this->assertSame(290000, $prices['DT-YDP70HQ']['gia_sau_giam']);
        $this->assertDatabaseCount('quy_cach_khuyen_mai', 1);
    }

    public function test_snapshot_exposes_allowed_transitions_to_admin_only(): void
    {
        $order = $this->postJson('/api/don-hang', $this->payload())->assertOk()->json('order');
        $this->getJson('/api/store')->assertJsonPath('db.don_hang.0.trang_thai_tiep_theo', []);
        $this->login();
        $this->getJson('/api/store')->assertJsonPath('db.don_hang.0.trang_thai_tiep_theo', ['da_xac_nhan', 'da_huy']);
        $id = $order['ma_don_hang'];
        foreach (['da_xac_nhan', 'dang_giao', 'giao_that_bai'] as $status) {
            $this->patchJson("/api/admin/don-hang/$id/trang-thai", ['status' => $status, 'reason' => 'Hẹn lại'])->assertOk();
        }
        $this->getJson('/api/store')->assertJsonPath('db.don_hang.0.trang_thai_tiep_theo', ['dang_giao', 'da_hoan_hang']);
    }
}
