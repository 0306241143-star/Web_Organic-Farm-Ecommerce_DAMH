<?php

namespace App\Console\Commands;

use App\Models\DiaChiGiaoHang;
use App\Models\GiaoHang;
use App\Models\KhieuNai;
use App\Models\NguoiDung;
use App\Models\TepBangChung;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class EncryptSensitiveData extends Command
{
    protected $signature = 'security:encrypt-sensitive-data';
    protected $description = 'Encrypt existing PII and private file references without changing primary keys.';

    public function handle(): int
    {
        DB::transaction(function (): void {
            NguoiDung::query()->whereNotNull('So_dien_thoai')->eachById(function (NguoiDung $user): void {
                $user->save();
            });

            DiaChiGiaoHang::query()->eachById(function (DiaChiGiaoHang $address): void {
                $address->save();
            });

            KhieuNai::query()->eachById(function (KhieuNai $claim): void {
                $claim->save();
            });

            TepBangChung::query()->eachById(function (TepBangChung $evidence): void {
                $evidence->save();
            });

            GiaoHang::query()->whereNotNull('Ma_van_don')->eachById(function (GiaoHang $delivery): void {
                $delivery->save();
            });
        });

        $this->components->info('Đã mã hóa các trường PII và đường dẫn nội dung nhạy cảm.');
        return self::SUCCESS;
    }
}
