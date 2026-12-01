<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('nguoi_dung', function (Blueprint $table) {
            $table->text('Totp_secret')->nullable()->after('Mat_khau_ma_hoa');
            $table->timestamp('Totp_enabled_at')->nullable()->after('Totp_secret');
        });
    }

    public function down(): void
    {
        Schema::table('nguoi_dung', function (Blueprint $table) {
            $table->dropColumn(['Totp_secret', 'Totp_enabled_at']);
        });
    }
};
