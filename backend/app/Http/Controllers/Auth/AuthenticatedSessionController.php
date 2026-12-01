<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Models\NguoiDung;
use App\Traits\ApiResponse;
use Illuminate\Auth\Events\Lockout;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Cache;
use Illuminate\Validation\ValidationException;

class AuthenticatedSessionController extends Controller
{
    use ApiResponse;

    public function store(Request $request): JsonResponse
    {
        // Xác thực email và mật khẩu với thông báo lỗi phù hợp cho người dùng.
        $validated = $request->validate([
            'email'    => ['required', 'string', 'email'],
            'password' => ['required', 'string'],
        ], [
            'email.required'    => 'Vui lòng nhập địa chỉ email.',
            'email.email'       => 'Địa chỉ email không đúng định dạng.',
            'password.required' => 'Vui lòng nhập mật khẩu.',
        ]);

        // Giới hạn số lần đăng nhập sai theo tổ hợp email và địa chỉ IP.
        $throttleKey = Str::transliterate(Str::lower($validated['email']) . '|' . $request->ip());

        if (RateLimiter::tooManyAttempts($throttleKey, 5)) {
            event(new Lockout($request));
            $seconds = RateLimiter::availableIn($throttleKey);

            throw ValidationException::withMessages([
                'email' => ["Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau {$seconds} giây."],
            ]);
        }

        // Tải vai trò và quyền để trả về thông tin phiên người dùng đầy đủ.
        $user = NguoiDung::with('vaiTro.quyens')
            ->where('Email', Str::lower(trim($validated['email'])))
            ->first();

        if (! $user || ! Hash::check($validated['password'], $user->Mat_khau_ma_hoa)) {
            RateLimiter::hit($throttleKey);

            throw ValidationException::withMessages([
                'email' => ['Email hoặc mật khẩu không chính xác.'],
            ]);
        }

        // Xóa bộ đếm khi đăng nhập thành công trước khi kiểm tra tình trạng tài khoản.
        RateLimiter::clear($throttleKey);

        if ($user->Trang_thai === 'Khoa') {
            return $this->errorResponse(
                message: 'Tài khoản của bạn đã bị khóa. Vui lòng liên hệ Quản trị viên.',
                status: 403,
                errorCode: self::ERR_FORBIDDEN,
                errors: [
                    'email' => ['Tài khoản này đã bị khóa do vi phạm chính sách hoặc bởi Quản trị viên.'],
                ]
            );
        }

        if (in_array($user->getRoleSlug(), ['admin', 'sales', 'farm_staff'], true)) {
            $challenge = Str::random(40);

            if ($user->Totp_enabled_at === null || empty($user->Totp_secret)) {
                Cache::put('mfa_setup_'.$challenge, (int) $user->Ma_nguoi_dung, 600);

                return $this->successResponse(
                    message: 'Tài khoản yêu cầu thiết lập xác thực hai bước.',
                    data: [
                        'mfa_required' => true,
                        'mfa_setup_required' => true,
                        'challenge' => $challenge,
                    ],
                    status: 202
                );
            }

            Cache::put('mfa_login_'.$challenge, (int) $user->Ma_nguoi_dung, 300);

            return $this->successResponse(
                message: 'Vui lòng nhập mã xác thực MFA.',
                data: [
                    'mfa_required' => true,
                    'mfa_setup_required' => false,
                    'challenge' => $challenge,
                ],
                status: 202
            );
        }

        // Chuẩn hóa vai trò và tạo token truy cập cho phiên hiện tại.
        $normalizedRole = $user->getRoleSlug();
        $token = $user->createToken('auth_token')->plainTextToken;

        $userData = [
            'id'          => $user->Ma_nguoi_dung,
            'name'        => $user->Ho_ten,
            'email'       => $user->Email,
            'phone'       => $user->So_dien_thoai,
            'role'        => $normalizedRole,
            'roles'       => [$normalizedRole],
            'status'      => $user->Trang_thai,
            'permissions' => $user->vaiTro?->quyens->pluck('Ten_quyen')->toArray() ?? [],
        ];

        return $this->successResponse(
            message: 'Đăng nhập thành công.',
            data: [
                'user'  => $userData,
                'token' => $token,
            ]
        );
    }

    public function destroy(Request $request): JsonResponse
    {
        $request->user()?->currentAccessToken()?->delete();

        return $this->successResponse(message: 'Đăng xuất thành công.');
    }
}