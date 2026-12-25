<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Chỉ chuyển toàn bộ sản phẩm khi chính lần chạy này tạo bảng SKU.
        // Bảng đã tồn tại có thể rỗng vì quản trị viên đã gỡ khuyến mãi.
        if (Schema::hasTable('quy_cach_khuyen_mai')) {
            return;
        }

        $hasLegacy = Schema::hasTable('san_pham_khuyen_mai');
        if ($hasLegacy) {
            // Kiểm tra trước CREATE TABLE vì MariaDB tự commit khi chạy DDL.
            $missing = DB::table('san_pham_khuyen_mai as spkm')
                ->leftJoin('quy_cach as qc', 'qc.ma_san_pham', '=', 'spkm.ma_san_pham')
                ->whereNull('qc.ma_quy_cach')
                ->first(['spkm.ma_san_pham', 'spkm.ma_khuyen_mai']);

            if ($missing) {
                throw new RuntimeException("Cần tạo quy cách cho ma_san_pham={$missing->ma_san_pham}, ma_khuyen_mai={$missing->ma_khuyen_mai} trước khi nâng cấp.");
            }
        }

        Schema::create('quy_cach_khuyen_mai', function (Blueprint $table) {
            $table->foreignId('ma_quy_cach')->constrained('quy_cach', 'ma_quy_cach')->cascadeOnDelete();
            $table->foreignId('ma_khuyen_mai')->constrained('khuyen_mai', 'ma_khuyen_mai');
            $table->primary(['ma_quy_cach', 'ma_khuyen_mai']);
        });

        if ($hasLegacy) {
            $legacyAssignments = DB::table('san_pham_khuyen_mai as spkm')
                ->join('quy_cach as qc', 'qc.ma_san_pham', '=', 'spkm.ma_san_pham')
                ->select('qc.ma_quy_cach', 'spkm.ma_khuyen_mai');

            DB::table('quy_cach_khuyen_mai')->insertUsing(['ma_quy_cach', 'ma_khuyen_mai'], $legacyAssignments);
        }
    }

    public function down(): void
    {
        // Nếu xóa bảng SKU đang rỗng, lần chạy sau sẽ áp lại các ưu đãi đã gỡ.
        if (Schema::hasTable('san_pham_khuyen_mai') && DB::table('san_pham_khuyen_mai')->exists()) {
            throw new RuntimeException('Cần đối chiếu khuyến mãi cũ trước khi hoàn tác chuyển đổi SKU.');
        }

        if (Schema::hasTable('quy_cach_khuyen_mai') && DB::table('quy_cach_khuyen_mai')->exists()) {
            throw new RuntimeException('Cần sao lưu và chuyển dữ liệu khuyến mãi trước khi hoàn tác.');
        }

        Schema::dropIfExists('quy_cach_khuyen_mai');
    }
};
