<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Models\NguoiDung;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class MfaController extends Controller
{
    use ApiResponse;

    public function setup(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'challenge' => ['required', 'string'],
        ]);

        $userId = Cache::pull('mfa_setup_'.$validated['challenge']);
        if (! is_numeric($userId)) {
            throw ValidationException::withMessages(['challenge' => ['Phiên thiết lập MFA đã hết hạn hoặc không hợp lệ.']]);
        }

        $user = NguoiDung::query()->findOrFail((int) $userId);
        if (in_array($user->getRoleSlug(), ['customer'], true) || $user->Totp_enabled_at !== null) {
            throw ValidationException::withMessages(['challenge' => ['Tài khoản không cần thiết lập MFA hoặc đã bật MFA.']]);
        }

        $google2fa = app('pragmarx.google2fa');
        $secret = $google2fa->generateSecretKey();
        $challenge = Str::random(40);
        Cache::put('mfa_enable_'.$challenge, [(int) $user->Ma_nguoi_dung, $secret], 600);

        $qrCode = $google2fa->getQRCodeInline(
            config('app.name', 'XanhFarm'),
            $user->Email,
            $secret
        );

        return $this->successResponse(
            message: 'Tạo bí mật MFA thành công.',
            data: [
                'challenge' => $challenge,
                'secret' => $secret,
                'qr_code' => $qrCode,
            ]
        );
    }

    public function enable(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'challenge' => ['required', 'string'],
            'code' => ['required', 'digits:6'],
        ]);

        $pending = Cache::pull('mfa_enable_'.$validated['challenge']);
        if (! is_array($pending) || count($pending) !== 2) {
            throw ValidationException::withMessages(['challenge' => ['Phiên thiết lập MFA đã hết hạn hoặc không hợp lệ.']]);
        }

        [$userId, $secret] = $pending;
        $google2fa = app('pragmarx.google2fa');
        if (! $google2fa->verifyKey($secret, $validated['code'])) {
            throw ValidationException::withMessages(['code' => ['Mã xác thực MFA không chính xác.']]);
        }

        $user = NguoiDung::query()->findOrFail((int) $userId);
        $user->Totp_secret = $secret;
        $user->Totp_enabled_at = now();
        $user->save();
        $user->tokens()->delete();

        activity()
            ->causedBy($user)
            ->performedOn($user)
            ->event('mfa_enabled')
            ->log('Tài khoản đã bật MFA');

        return $this->successResponse(
            message: 'Đã bật MFA cho tài khoản. Vui lòng đăng nhập lại.',
            data: null
        );
    }

    public function verify(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'challenge' => ['required', 'string'],
            'code' => ['required', 'digits:6'],
        ]);

        $userId = Cache::pull('mfa_login_'.$validated['challenge']);
        if (! is_numeric($userId)) {
            throw ValidationException::withMessages(['challenge' => ['Phiên đăng nhập MFA đã hết hạn hoặc không hợp lệ.']]);
        }

        $user = NguoiDung::query()->with('vaiTro.quyens')->findOrFail((int) $userId);
        if ($user->Trang_thai === 'Khoa' || ! is_string($user->Totp_secret) || $user->Totp_secret === '') {
            throw ValidationException::withMessages(['challenge' => ['Tài khoản không thể hoàn tất xác thực MFA.']]);
        }

        $google2fa = app('pragmarx.google2fa');
        if (! $google2fa->verifyKey($user->Totp_secret, $validated['code'])) {
            throw ValidationException::withMessages(['code' => ['Mã xác thực MFA không chính xác.']]);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return $this->successResponse(
            message: 'Xác thực MFA thành công.',
            data: [
                'user' => [
                    'id' => $user->Ma_nguoi_dung,
                    'name' => $user->Ho_ten,
                    'email' => $user->Email,
                    'phone' => $user->So_dien_thoai,
                    'role' => $user->getRoleSlug(),
                    'roles' => [$user->getRoleSlug()],
                    'status' => $user->Trang_thai,
                    'permissions' => $user->vaiTro?->quyens->pluck('Ten_quyen')->toArray() ?? [],
                ],
                'token' => $token,
            ]
        );
    }
}
