<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const TABLES = [
        'danh_muc', 'san_pham', 'san_pham_danh_muc', 'anh_san_pham',
        'banner', 'khuyen_mai', 'san_pham_khuyen_mai', 'khach_hang',
        'xac_thuc_otp', 'quan_tri_vien', 'don_hang', 'chi_tiet_don_hang',
    ];

    public function up(): void
    {
        if (DB::connection()->getDriverName() !== 'mysql') {
            throw new RuntimeException('Schema DT WEB cần MySQL/MariaDB. Cấu hình DB_CONNECTION=mysql trong .env.');
        }

        foreach (self::TABLES as $table) {
            if (Schema::hasTable($table)) {
                throw new RuntimeException("Bảng {$table} đã tồn tại. Dùng database phát triển trống; không migrate chồng lên SQL đã import.");
            }
        }

        // Keep a single DDL source for both Laravel and manual SQL imports.
        $sql = file_get_contents(database_path('schema/dt_web.sql'));

        try {
            // This reviewed schema contains only CREATE TABLE statements, no routines.
            foreach (explode(';', $sql) as $statement) {
                if (trim($statement) !== '') {
                    DB::unprepared($statement);
                }
            }
        } catch (Throwable $exception) {
            // MySQL DDL is not transactional. Only clean tables from this fresh run.
            $this->down();
            throw $exception;
        }
    }

    public function down(): void
    {
        foreach (array_reverse(self::TABLES) as $table) {
            Schema::dropIfExists($table);
        }
    }
};
