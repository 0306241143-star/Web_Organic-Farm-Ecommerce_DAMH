# XanhFarm - Hệ thống thương mại điện tử nông sản sạch

XanhFarm là ứng dụng web thương mại điện tử cho nông sản sạch, gồm frontend React và REST API Laravel. Hệ thống kết nối khách hàng, nhân viên nông trại, nhân viên bán hàng và quản trị viên trong một quy trình quản lý mua bán, canh tác, tồn kho và truy xuất nguồn gốc.

## Mục lục

- [Chức năng chính](#chức-năng-chính)
- [Vai trò người dùng](#vai-trò-người-dùng)
- [Công nghệ sử dụng](#công-nghệ-sử-dụng)
- [Cấu trúc thư mục](#cấu-trúc-thư-mục)
- [Yêu cầu môi trường](#yêu-cầu-môi-trường)
- [Cài đặt và chạy dự án](#cài-đặt-và-chạy-dự-án)
- [Cấu hình cơ sở dữ liệu](#cấu-hình-cơ-sở-dữ-liệu)
- [Tài khoản dữ liệu mẫu](#tài-khoản-dữ-liệu-mẫu)
- [Tích hợp bên thứ ba](#tích-hợp-bên-thứ-ba)
- [Kiểm thử và build](#kiểm-thử-và-build)
- [Các lệnh hữu ích](#các-lệnh-hữu-ích)
- [Threat modeling và bảo mật](#threat-modeling-và-bảo-mật)
- [Tài liệu và minh chứng](#tài-liệu-và-minh-chứng)
- [Thành viên thực hiện](#thành-viên-thực-hiện)

## Chức năng chính

### Khách vãng lai

- Xem trang chủ, danh mục và danh sách sản phẩm.
- Tìm kiếm, lọc và xem chi tiết nông sản.
- Xem câu chuyện thương hiệu và nông trại.
- Tra cứu nguồn gốc theo mã QR.

### Khách hàng

- Đăng ký, đăng nhập, đăng xuất và khôi phục mật khẩu.
- Quản lý thông tin cá nhân, địa chỉ giao hàng và giỏ hàng.
- Báo giá, đặt hàng và thanh toán COD hoặc ApiPay.
- Theo dõi trạng thái và hủy đơn hàng khi được phép.
- Đăng ký, tạm dừng, tiếp tục hoặc hủy gói nông sản định kỳ.
- Xem lịch sử điểm thưởng.
- Gửi khiếu nại kèm bằng chứng trong 24 giờ kể từ khi giao hàng thành công.

### Nhân viên nông trại

- Quản lý mùa vụ và lô đất canh tác.
- Ghi nhật ký canh tác.
- Quản lý lô thu hoạch.
- Ghi nhận hao hụt.
- Quản lý chứng nhận, hồ sơ kiểm định và mã truy xuất QR.

### Nhân viên bán hàng

- Xử lý đơn hàng và điều phối giao hàng.
- Cập nhật trạng thái thanh toán và giao hàng.
- Quản lý tồn kho theo nguyên tắc FEFO.
- Quản lý Flash Sale.
- Xử lý khiếu nại khách hàng.
- Kiểm tra tồn kho và cảnh báo thiếu hàng cho đơn định kỳ.

### Quản trị viên

- Quản lý tài khoản, vai trò và phân quyền.
- Quản lý danh mục và sản phẩm.
- Quản lý gói nông sản định kỳ.
- Cấu hình phí vận chuyển, điểm thưởng và hồ sơ nông trại.
- Xem báo cáo doanh thu, đơn hàng, hao hụt và khách mua lại.

## Vai trò người dùng

| Vai trò hiển thị | Vai trò trong hệ thống | Quyền truy cập chính |
| --- | --- | --- |
| Quản trị viên | `admin` | Quản lý tài khoản, danh mục, sản phẩm, cấu hình và báo cáo |
| Nhân viên bán hàng | `sales` | Đơn hàng, giao hàng, kho FEFO, Flash Sale và khiếu nại |
| Nhân viên nông trại | `farm_staff` | Mùa vụ, nhật ký, lô thu hoạch, chứng nhận và truy xuất |
| Khách hàng | `customer` | Giỏ hàng, mua hàng, gói định kỳ, điểm thưởng và khiếu nại |

Backend sử dụng Laravel Sanctum để xác thực phiên làm việc và middleware RBAC để kiểm tra vai trò cùng quyền truy cập.

## Công nghệ sử dụng

### Frontend

- React 19
- Vite 8
- React Router 7
- Tailwind CSS 4
- Axios
- Lucide React
- Oxlint

### Backend

- PHP 8.2 trở lên
- Laravel 12
- Laravel Sanctum
- Spatie Laravel Permission
- Spatie Media Library
- Laravel Query Builder
- Laravel DOMPDF
- Simple QRCode
- Maatwebsite Excel
- PHPUnit

### Cơ sở dữ liệu

- SQLite cho phát triển và kiểm thử.
- MySQL 8+ cho môi trường triển khai.

## Cấu trúc thư mục

```text
.
├── backend/
│   ├── app/
│   │   ├── Console/Commands/       # Lệnh tự động cho đơn hàng và trạng thái kho
│   │   ├── Http/
│   │   │   ├── Controllers/Api/    # Controller theo vai trò và chức năng
│   │   │   ├── Middleware/         # Xác thực vai trò và quyền
│   │   │   └── Requests/          # Validation dữ liệu đầu vào
│   │   ├── Models/                 # Eloquent model
│   │   └── Services/               # Thanh toán, kho, giao hàng và lưu trữ
│   ├── database/
│   │   ├── migrations/             # Cấu trúc cơ sở dữ liệu
│   │   └── seeders/                # Dữ liệu khởi tạo
│   ├── routes/api/                 # Route công khai và theo vai trò
│   ├── tests/                      # Kiểm thử feature và unit
│   ├── .env.example
│   └── composer.json
│
└── frontend/
    ├── public/
    ├── src/
    │   ├── components/             # Component giao diện dùng chung và theo vai trò
    │   ├── context/                # Auth context và state chung
    │   ├── hooks/
    │   ├── layouts/
    │   ├── pages/
    │   ├── routes/
    │   └── services/               # Gọi REST API
    ├── .env.example
    └── package.json
```

## Yêu cầu môi trường

- PHP 8.2 trở lên.
- Composer.
- Node.js 20.19+ hoặc 22.13+.
- npm.
- MySQL 8+ nếu không sử dụng SQLite.

## Cài đặt và chạy dự án

### 1. Cài đặt Backend

Mở PowerShell tại thư mục gốc và chạy:

```powershell
cd backend
composer install
Copy-Item .env.example .env
php artisan key:generate
```

Tạo SQLite database nếu dùng cấu hình mặc định:

```powershell
if (-not (Test-Path database\database.sqlite)) {
    New-Item -ItemType File -Path database\database.sqlite | Out-Null
}
```

Chạy migration và nạp dữ liệu mẫu:

```powershell
php artisan migrate --seed
```

Khởi động API:

```powershell
php artisan serve
```

Backend mặc định chạy tại `https://127.0.0.1:8000`.

Endpoint kiểm tra kết nối:

```text
GET https://127.0.0.1:8000/api/ping
```

### 2. Cài đặt Frontend

Mở terminal mới tại thư mục gốc:

```powershell
cd frontend
npm ci
Copy-Item .env.example .env
npm run dev
```

Frontend mặc định chạy tại địa chỉ được Vite hiển thị trong terminal, thường là `https://localhost:5173`.

Nội dung mặc định của `frontend/.env`:

```env
VITE_API_URL=https://127.0.0.1:8000/api
```

Nếu backend sử dụng địa chỉ khác, thay đổi `VITE_API_URL` cho phù hợp.

### 3. Chạy dịch vụ nền

Mở terminal mới trong thư mục `backend` để chạy queue:

```powershell
php artisan queue:work --tries=3
```

Chạy scheduler để xử lý các tác vụ định kỳ:

```powershell
php artisan schedule:work
```

## Cấu hình cơ sở dữ liệu

`.env.example` mặc định sử dụng SQLite. Nếu chuyển sang MySQL, cập nhật các giá trị sau trong `backend/.env`:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=xanhfarm
DB_USERNAME=root
DB_PASSWORD=
```

Tạo database trong MySQL:

```sql
CREATE DATABASE xanhfarm
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
```

Sau đó chạy lại:

```powershell
cd backend
php artisan migrate --seed
```

> `php artisan migrate:fresh --seed` xóa toàn bộ bảng hiện có trước khi tạo lại database. Chỉ chạy lệnh này trong môi trường phát triển.

## Tài khoản dữ liệu mẫu

Mật khẩu chung của các tài khoản seed là `password`. Chỉ sử dụng cho môi trường local và đổi mật khẩu trước khi triển khai.

| Vai trò | Email | Khu vực truy cập |
| --- | --- | --- |
| Admin | `admin@nongsansach.vn` | `/admin` |
| Sales | `sales.ha@nongsansach.vn` | `/sales/orders` |
| Nhân viên nông trại | `farm.kythuat@nongsansach.vn` | `/farm/seasons` |
| Khách hàng | `ngocanh.khach@gmail.com` | Trang cửa hàng |

## Tích hợp bên thứ ba

### ApiPay

Cấu hình trong `backend/.env`:

```env
APIPAY_API_BASE_URL=https://app.apipay.vn/v1/client
APIPAY_DASHBOARD_URL=https://my.apipay.vn
APIPAY_ACCESS_KEY=
APIPAY_SECRET_KEY=
APIPAY_WEBHOOK_SECRET=
APIPAY_WEBHOOK_URL=
APIPAY_BANK_PUBLIC_ID=test_bank_7bba1426e98438a8
APIPAY_BANK_NAME=ApiPay
```

Webhook ApiPay phải được gửi đến URL công khai, có thể truy cập từ ApiPay và được xác minh bằng khóa bí mật ở backend.

### Goong Maps

```env
GOONG_API_KEY=
GOONG_DISTANCE_MATRIX_URL=https://rsapi.goong.io/DistanceMatrix
GOONG_GEOCODING_URL=https://rsapi.goong.io/Geocode
SHIPPING_PRICE_PER_KM=2000
```

Goong Maps dùng để chuyển địa chỉ thành tọa độ và tính khoảng cách giao hàng.

### Cloudflare R2

Cấu hình các biến R2 trong `backend/.env` khi sử dụng lưu trữ media hoặc tài liệu trên R2:

```env
R2_ACCESS_KEY_ID=
R2_SECRET_ACCESS_KEY=
R2_BUCKET=
R2_ENDPOINT=
R2_DEFAULT_REGION=auto
R2_URL=
R2_USE_PATH_STYLE_ENDPOINT=false
```

Nếu dự án là repository công khai, không push file `.env`, access key, secret key hoặc webhook secret. Trong chế độ đóng gói toàn bộ dữ liệu hiện tại, `.gitignore` đang để trống; cần thay thế secret bằng placeholder trước khi commit.

## Kiểm thử và build

Chạy toàn bộ kiểm thử backend:

```powershell
cd backend
php artisan test
```

Kiểm tra lint frontend:

```powershell
cd frontend
npm run lint
```

Build frontend cho production:

```powershell
npm run build
```

Kết quả build được tạo tại `frontend/dist`.

### Cấu hình bảo mật môi trường

Các giá trị `.env` sau được dùng để áp dụng chính sách CORS và thời hạn token:

```env
APP_ENV=production
APP_DEBUG=false
FRONTEND_URL=https://your-frontend-domain.example
FRONTEND_URLS=https://your-frontend-domain.example
SANCTUM_EXPIRATION=480
```

- `.gitignore` ở thư mục gốc, backend và frontend đang để trống theo yêu cầu đóng gói toàn bộ dữ liệu. Hệ thống Git vì vậy có thể theo dõi `.env`, database, khóa API, dependency và file build. Không đưa repository công khai khi thư mục chứa secret thật.
- Xóa hoặc thay placeholder cho mọi secret trong `backend/.env` và `frontend/.env` trước khi push repository công khai.
- Nếu cần triển khai production an toàn, bật lại `.gitignore` cho `.env`, `*.sqlite`, `node_modules/`, `vendor/`, `dist/` và log/runtime data.
- Chỉ đặt một hoặc nhiều origin frontend hợp lệ trong `FRONTEND_URLS`, phân tách bằng dấu phẩy.
- `SANCTUM_EXPIRATION` tính bằng phút.
- Không sử dụng `APP_DEBUG=true` trên production.
- ApiPay, Goong Maps và R2 credential chỉ được cấu hình ở backend.
- `Totp_*` được dùng để thiết lập MFA TOTP cho tài khoản `admin`, `sales` và `farm_staff`.
- Chạy `php artisan migrate --force` sau khi cập nhật để tạo bảng audit và cột MFA.
- Chạy `php artisan security:encrypt-sensitive-data` một lần sau khi triển khai để mã hóa dữ liệu PII hiện có.
- Các trường PII được mã hóa hai chiều bằng Laravel Encryption: số điện thoại, địa chỉ nhận hàng, nội dung khiếu nại, đường dẫn bằng chứng và mã vận đơn.
- Mật khẩu tiếp tục dùng băm BCrypt/Hash Laravel, không lưu hoặc mã hóa mật khẩu dưới dạng văn bản có thể giải mã.
- `APP_KEY` và toàn bộ secret bên thứ ba phải được quản lý riêng ở production; sao lưu khóa mã hóa cùng quy trình bảo vệ backup.

## Các lệnh hữu ích

```powershell
# Xóa cache cấu hình backend
cd backend
php artisan optimize:clear

# Chạy migration mới
php artisan migrate

# Chạy migration và dữ liệu mẫu
php artisan migrate --seed

# Xem danh sách route API
php artisan route:list

# Định dạng code PHP
./vendor/bin/pint

# Chạy backend bằng lệnh dev tổng hợp của Composer
composer run dev

# Chạy frontend
cd ../frontend
npm run dev
```

## Threat modeling và bảo mật

Phần này mô tả các rủi ro thiết kế cần xem xét và trạng thái đối chiếu với mã nguồn hiện tại. Đánh giá này ở mức architecture-based review, chưa thay thế kiểm thử thâm nhập, pentest hoặc cấu hình audit cho môi trường production.

### Sơ đồ vùng tin cậy

```text
Khách hàng / Nhân viên / Quản trị viên
                  |
                  v
Frontend React + Vite
                  |
                  | REST/JSON + Sanctum Bearer Token
                  v
Laravel API + RBAC + Middleware
                  |
                  +--> Database
                  +--> ApiPay
                  +--> Goong Maps
                  +--> Media Storage
                  +--> Queue / Scheduler
                  +--> Audit và Log
```

### Các tài sản cần bảo vệ

- Tài khoản, token xác thực và thông tin cá nhân.
- Địa chỉ giao hàng, lịch sử mua hàng và điểm thưởng.
- Thông tin thanh toán, mã giao dịch và trạng thái đơn hàng.
- Tồn kho, lịch sử điều chỉnh kho và dữ liệu FEFO.
- Mùa vụ, lô thu hoạch, chứng nhận và dữ liệu truy xuất QR.
- Khóa ApiPay, khóa Goong Maps, khóa R2 và webhook secret.
- Bằng chứng khiếu nại, nhật ký nông trại và tài liệu kiểm định.
- Cấu hình vận hành, phân quyền và dữ liệu báo cáo.

### Trạng thái kiểm soát hiện tại

Các kiểm tra sau dựa trên source code hiện tại và kiểm thử trong repository. Kết quả không khẳng định rằng kiểm soát đã được triển khai an toàn trong production.

| Khu vực | Kiểm soát hiện có | Trạng thái |
| --- | --- | --- |
| Xác thực và RBAC | Sanctum, middleware `role`, `permission`, kiểm tra tài khoản khóa và thời hạn token 480 phút | Đã áp dụng; cần kiểm tra thêm object-level authorization theo từng endpoint |
| MFA tài khoản đặc quyền | TOTP cho `admin`, `sales`, `farm_staff`; challenge/setup/verify bằng cache ngắn hạn | Đã áp dụng |
| Thanh toán | Webhook ApiPay dùng HMAC, kiểm tra amount, reference, transaction, replay và cộng điểm idempotent | Đã áp dụng kiểm soát cơ bản; cần audit cấu hình production |
| Tồn kho và race condition | Sử dụng `lockForUpdate`, database transaction và FEFO trong luồng đặt hàng | Đã áp dụng; cần chạy kiểm thử MySQL concurrency |
| Upload | Validation loại file, dung lượng và giới hạn cho khiếu nại, sản phẩm, chứng nhận và media nông trại | Cần phân biệt storage public/private và kiểm tra malware |
| Queue và Scheduler | Có command cho đơn chờ thanh toán, đơn định kỳ và trạng thái hạn sử dụng | Cần kiểm tra retry, idempotency và cảnh báo job thất bại |
| Rate limiting | Throttle đăng nhập/đăng ký, API theo vai trò, API công khai và webhook | Đã áp dụng ở tầng route |
| CORS | Allowlist origin, method và header; chỉ cho phép localhost ở môi trường local | Đã áp dụng |
| Secrets và Git | Chỉ tài khoản GitHub `0306241143-star` được cấp quyền push/merge; cấu hình quyền này tại GitHub. Không commit `.env`, mật khẩu, token, khóa API, private key, dump database hoặc dữ liệu cá nhân | Cần cấu hình quyền repository/branch protection và giữ secret ngoài Git |
| Audit và logging | Laravel log, Spatie Activitylog được cài đặt và webhook ghi sự kiện lỗi/thành công | Cần xác định phạm vi audit, retention và log aggregation |
| Storage | Có hỗ trợ R2 và tùy chọn bucket/private/public | Cần xác định chính sách bucket, least privilege và rotation key |

Các kiểm soát thanh toán có thể đối chiếu tại [ApiPayWebhookController.php](backend/app/Http/Controllers/Api/Webhook/ApiPayWebhookController.php). Cấu hình middleware và exception JSON nằm tại [bootstrap/app.php](backend/bootstrap/app.php).

### Nhóm rủi ro cần ưu tiên

| Ưu tiên | Rủi ro | Yêu cầu triển khai |
| --- | --- | --- |
| P0 | Secrets management | Khi bật lại bảo vệ Git, không commit `.env`, secret hoặc khóa API; dùng secret manager hoặc biến môi trường production |
| P0 | Webhook và thanh toán | Xác minh chữ ký, amount, reference, replay và transaction; đối soát giao dịch định kỳ |
| P1 | Object-level authorization | Khách hàng chỉ truy cập đơn, địa chỉ, khiếu nại và gói thuộc về tài khoản của mình |
| P1 | Phân quyền nhân viên | Tách phạm vi dữ liệu, action và thao tác nhạy cảm theo vai trò và khu vực nghiệp vụ |
| P1 | Session và token | Thiết lập thời hạn token, thu hồi khi khóa tài khoản/đăng xuất, blacklist thiết bị khi cần |
| P1 | XSS và CSRF | Dùng HTTPS, sanitize dữ liệu hiển thị, cấu hình CORS theo origin và chính sách xác thực phù hợp |
| P1 | PII và retention | Xác định dữ liệu cá nhân lưu giữ bao lâu, mã hóa dữ liệu nhạy cảm và quy trình xóa |
| P1 | Race condition kho hàng | Giữ lock trong transaction, kiểm thử đặt hàng đồng thời và rollback |
| P1 | Business logic abuse | Kiểm tra giá, giới hạn Flash Sale, điểm thưởng, gói định kỳ và idempotency key ở backend |
| P1 | Upload và storage | Allowlist file, kiểm tra MIME thực tế, private bucket, signed URL và retention bằng chứng |
| P1 | Queue và Scheduler | Tác vụ idempotent, retry có backoff, timeout, failed-job alert và transaction recovery |
| P1 | Audit và monitoring | Ghi actor, action, target, timestamp và kết quả cho role, thanh toán, kho, điểm thưởng và cấu hình |
| P2 | QR truy xuất | Chỉ dùng QR để truy cập dữ liệu; kiểm soát quyền cập nhật và lưu lịch sử thay đổi |
| P2 | Goong Maps | Backend kiểm tra địa chỉ, giới hạn quota, timeout, fallback và kiểm soát chi phí |

### Checklist trước production

- [ ] Bật HTTPS và cấu hình CORS theo domain production.
- [ ] Giới hạn `.env`, secret và khóa API ở hệ thống triển khai.
- [ ] Kiểm tra object-level authorization cho mọi endpoint theo ID.
- [ ] Xác minh chữ ký và idempotency của webhook ApiPay.
- [ ] Chạy kiểm thử đặt hàng, thanh toán và kho đồng thời.
- [ ] Thiết lập rate limiting cho đăng nhập, checkout, claim và upload.
- [ ] Phân biệt public/private storage và áp dụng least privilege cho R2.
- [ ] Kiểm tra file upload bằng danh sách MIME hợp lệ và giới hạn dung lượng.
- [ ] Bật audit cho thao tác role, thanh toán, kho, điểm thưởng và cấu hình.
- [ ] Không ghi password, token, secret hoặc dữ liệu thanh toán nhạy cảm trong log.
- [ ] Theo dõi failed jobs, exception, latency và API quota.
- [ ] Kiểm thử queue retry, duplicate job, timeout và recovery.
- [ ] Thiết lập retention và quy trình xóa PII/bằng chứng khi hết hạn.
- [ ] Xác nhận QR truy xuất chỉ hiển thị dữ liệu công khai phù hợp.
- [ ] Chạy security review và test plan trên môi trường staging trước khi phát hành.

## Tài liệu và minh chứng

- [Tài liệu bảo mật và hướng dẫn báo cáo lỗ hổng](SECURITY.md)
- [Ảnh giao diện XanhFarm (PDF)](Playwright-Report/reports/XanhFarm-Screenshots.pdf) — gồm ảnh Playwright theo khu vực.
- [Báo cáo kiểm thử giao diện](Playwright-Report/reports/test-summary.html)
- [Video demo tham khảo trên Google Drive](https://drive.google.com/file/d/1R_0Nk5XTYPwm-jr8IDpHP9-vKx2guv8A/view?usp=drive_link)
- [Video demo tích hợp Frontend và Backend](Tuan_06_CV_T02_B6_01_Le_Minh_Quan_Minh_Chung_FE_BE_Demo/03-video-demo/Tuan_06_CV_T02_B5_03_Le_Minh_Quan_Demo_Tich_Hop_FE.mp4)

## Thành viên thực hiện

| Họ và tên | Đóng góp chính |
| --- | --- |
| Nguyễn Hoài Linh | Khởi tạo ứng dụng, tích hợp API, xác thực và RBAC |
| Ngô Gia Bảo | Cơ sở dữ liệu, truy xuất QR, đơn hàng và kho FEFO |
| Lê Minh Quân | ApiPay, Goong Maps, chức năng khách hàng và bảo mật hệ thống |
| Nguyễn Vũ Anh Khoa | Layout, điều hướng và quản lý nông trại |
| Lê Minh Tài | Trang cửa hàng, thương hiệu, giao hàng và khiếu nại |
