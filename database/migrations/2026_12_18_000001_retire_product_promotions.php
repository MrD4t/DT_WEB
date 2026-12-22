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

        if (! Schema::hasTable('quy_cach_khuyen_mai')) {
            throw new RuntimeException('Thiếu bảng quy_cach_khuyen_mai. Kiểm tra migration chuyển khuyến mãi ngày 16/12 trước khi tiếp tục.');
        }

        // Mỗi cặp sản phẩm và khuyến mãi có phạm vi SKU riêng. Giữ nguyên mọi
        // lựa chọn hiện có, kể cả khi chỉ một SKU được giảm giá.
        $unresolved = DB::table('san_pham_khuyen_mai as old')
            ->leftJoin('quy_cach as qc', 'qc.ma_san_pham', '=', 'old.ma_san_pham')
            ->leftJoin('quy_cach_khuyen_mai as link', function ($join) {
                $join->on('link.ma_quy_cach', '=', 'qc.ma_quy_cach')
                    ->on('link.ma_khuyen_mai', '=', 'old.ma_khuyen_mai');
            })
            ->select('old.ma_san_pham', 'old.ma_khuyen_mai')
            ->groupBy('old.ma_san_pham', 'old.ma_khuyen_mai')
            ->havingRaw('COUNT(link.ma_quy_cach) = 0')
            ->first();

        if ($unresolved) {
            $pair = "ma_san_pham={$unresolved->ma_san_pham}, ma_khuyen_mai={$unresolved->ma_khuyen_mai}";
            $skus = DB::table('quy_cach')->where('ma_san_pham', $unresolved->ma_san_pham)
                ->orderBy('sku')->pluck('sku');

            if ($skus->isEmpty()) {
                throw new RuntimeException("Cần tạo quy cách cho {$pair} trước khi nâng cấp.");
            }

            // Không phân biệt được chưa chuyển với đã chủ động gỡ toàn bộ.
            throw new RuntimeException(
                "Cần đối chiếu {$pair} (SKU hiện có: {$skus->implode(', ')}). "
                .'Chọn lại các SKU được giảm hoặc xác nhận đã gỡ và xóa đúng liên kết cũ của cặp này, rồi chạy lại migration.'
            );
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
