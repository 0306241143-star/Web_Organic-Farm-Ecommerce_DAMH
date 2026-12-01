# Bảo mật XanhFarm

Tài liệu này tóm tắt các kiểm soát bảo mật của XanhFarm và các lưu ý trước khi triển khai. Threat model, danh sách rủi ro và checklist production chi tiết nằm trong [README — Threat modeling và bảo mật](README.md#threat-modeling-và-bảo-mật).

## Kiểm soát trong mã nguồn

- Laravel Sanctum xác thực API; middleware RBAC giới hạn chức năng theo vai trò.
- Tài khoản `admin`, `sales` và `farm_staff` sử dụng MFA TOTP.
- Route đăng nhập, đăng ký và MFA áp dụng rate limit.
- Webhook ApiPay xác minh chữ ký HMAC và các dữ liệu giao dịch.
- Các thao tác tồn kho dùng transaction và khóa bản ghi trong các luồng cần đồng bộ.
- Middleware đặt security headers; cấu hình production bổ sung HSTS và Content Security Policy.

Tham khảo triển khai: [SecurityHeaders.php](backend/app/Http/Middleware/SecurityHeaders.php), [api.php](backend/routes/api.php) và [RbacSecurityTest.php](backend/tests/Feature/RbacSecurityTest.php).

## Lưu ý triển khai

- Không commit `.env`, mật khẩu, token hoặc khóa dịch vụ; dùng secret manager/biến môi trường được bảo vệ.
- Bật HTTPS và cấu hình CORS theo đúng domain triển khai.
- Rà soát object-level authorization, quyền truy cập storage và chính sách lưu giữ dữ liệu cá nhân.
- Kiểm tra cấu hình bảo mật trên staging trước khi phát hành.

Tài liệu này không thay thế pentest hoặc security review trên môi trường triển khai thực tế. Khi phát hiện lỗ hổng, không công khai thông tin khai thác; hãy báo riêng cho nhóm duy trì dự án.
