<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('quy_cach_khuyen_mai')) {
            Schema::create('quy_cach_khuyen_mai', function (Blueprint $table) {
                $table->foreignId('ma_quy_cach')->constrained('quy_cach', 'ma_quy_cach')->cascadeOnDelete();
                $table->foreignId('ma_khuyen_mai')->constrained('khuyen_mai', 'ma_khuyen_mai');
                $table->primary(['ma_quy_cach', 'ma_khuyen_mai']);
            });
        }

    }

    public function down(): void
    {
        // The base schema owns this table. Never discard existing SKU assignments.
    }
};
