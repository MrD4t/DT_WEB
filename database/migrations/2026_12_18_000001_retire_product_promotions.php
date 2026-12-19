<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('san_pham_khuyen_mai')) {
            return;
        }

        $legacy = DB::table('san_pham_khuyen_mai as old')
            ->leftJoin('quy_cach as qc', 'qc.ma_san_pham', '=', 'old.ma_san_pham');
        if ((clone $legacy)->whereNull('qc.ma_quy_cach')->exists()) {
            throw new RuntimeException('Cần tạo quy cách cho sản phẩm đang có khuyến mãi trước khi nâng cấp.');
        }

        $missing = $legacy->leftJoin('quy_cach_khuyen_mai as current_link', function ($join) {
            $join->on('current_link.ma_quy_cach', '=', 'qc.ma_quy_cach')
                ->on('current_link.ma_khuyen_mai', '=', 'old.ma_khuyen_mai');
        })->whereNull('current_link.ma_quy_cach')
            ->select('qc.ma_quy_cach', 'old.ma_khuyen_mai');

        DB::table('quy_cach_khuyen_mai')->insertUsing(['ma_quy_cach', 'ma_khuyen_mai'], $missing);
        if ($missing->exists()) {
            throw new RuntimeException('Chưa chuyển đủ liên kết khuyến mãi.');
        }
        Schema::drop('san_pham_khuyen_mai');
    }

    public function down(): void
    {
        // SKU-specific assignments cannot be represented by a product-level pivot.
        if (DB::table('quy_cach_khuyen_mai')->exists()) {
            throw new RuntimeException('Cần sao lưu và chuyển dữ liệu khuyến mãi trước khi hoàn tác.');
        }
    }
};
