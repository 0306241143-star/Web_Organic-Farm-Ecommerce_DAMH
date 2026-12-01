<?php

namespace App\Models;

use App\Casts\FallbackEncrypted;
use Illuminate\Database\Eloquent\Model;

class DiaChiGiaoHang extends Model
{
    // Model lưu địa chỉ nhận hàng của người dùng.
    protected $table = 'Dia_chi_giao_hang';
    protected $primaryKey = 'Ma_dia_chi';
    // Cho phép ghi hàng loạt dữ liệu địa chỉ.
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'Ten_nguoi_nhan' => FallbackEncrypted::class,
            'So_dien_thoai_nguoi_nhan' => FallbackEncrypted::class,
            'Dia_chi_chi_tiet' => FallbackEncrypted::class,
            'Phuong_xa' => FallbackEncrypted::class,
            'Tinh_thanh' => FallbackEncrypted::class,
        ];
    }
}
