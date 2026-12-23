<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    protected $connection = 'zalo_bot';

    public function up(): void
    {
        $schema = Schema::connection($this->connection);

        if (! $schema->hasTable('zalo_phone_links')) {
            $schema->create('zalo_phone_links', function (Blueprint $table): void {
                $table->string('phone', 20)->primary();
                $table->string('chat_id', 100)->index();
                $table->string('zalo_user_id', 100)->nullable();
                $table->string('display_name', 191)->nullable();
                $table->string('chat_type', 20)->nullable();
                $table->string('note', 255)->nullable();
                $table->unsignedBigInteger('linked_at');
                $table->unsignedBigInteger('updated_at');
            });
        }

        if (! $schema->hasTable('zalo_otp_challenges')) {
            $schema->create('zalo_otp_challenges', function (Blueprint $table): void {
                $table->string('phone', 20)->primary();
                $table->char('otp_hmac', 64);
                $table->string('chat_id', 100);
                $table->unsignedBigInteger('created_at');
                $table->unsignedBigInteger('expires_at');
                $table->unsignedTinyInteger('attempts')->default(0);
                $table->unsignedBigInteger('verified_at')->nullable();
            });
        }

        if (! $schema->hasTable('zalo_otp_send_logs')) {
            $schema->create('zalo_otp_send_logs', function (Blueprint $table): void {
                $table->id();
                $table->string('phone', 20);
                $table->unsignedBigInteger('sent_at');
                $table->index(['phone', 'sent_at'], 'idx_zalo_otp_send_logs_phone_sent');
            });
        }

        if (! $schema->hasTable('zalo_chats')) {
            $schema->create('zalo_chats', function (Blueprint $table): void {
                $table->string('chat_id', 100)->primary();
                $table->string('zalo_user_id', 100)->nullable();
                $table->string('display_name', 191)->nullable();
                $table->string('chat_type', 20)->nullable();
                $table->unsignedBigInteger('first_seen_at');
                $table->unsignedBigInteger('last_seen_at');
            });
        }

        if (! $schema->hasTable('zalo_processed_messages')) {
            $schema->create('zalo_processed_messages', function (Blueprint $table): void {
                $table->string('message_id', 120)->primary();
                $table->unsignedBigInteger('processed_at');
            });
        }
    }

    public function down(): void
    {
        $schema = Schema::connection($this->connection);
        $schema->dropIfExists('zalo_processed_messages');
        $schema->dropIfExists('zalo_chats');
        $schema->dropIfExists('zalo_otp_send_logs');
        $schema->dropIfExists('zalo_otp_challenges');
        $schema->dropIfExists('zalo_phone_links');
    }
};
