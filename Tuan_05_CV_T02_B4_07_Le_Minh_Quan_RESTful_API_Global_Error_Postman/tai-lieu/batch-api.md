# XanhFarm API - CRUD, giỏ hàng, FEFO va QR

## Quy uoc

- Base URL Local: `http://127.0.0.1:8000/api`.
- Các route hiện tại **không** có prefix `/api/v1`; dùng URI trong bảng bên dưới.
- API farm yêu cầu Sanctum Bearer token của vai trò `farm_staff`.
- API customer yêu cầu token vai trò `customer`; API sales yêu cầu vai trò `sales`.
- Gửi header `Accept: application/json` để nhận lỗi theo JSON envelope.
- Postman Collection: `backend/postman/XanhFarm_Tuan5.postman_collection.json`.

## CRUD lô hàng

| Method | Endpoint | Quyền | Mục đích | Thành công |
|---|---|---|---|---|
| GET | `/farm/batches` | farm_staff | Danh sách và thống kê lô | 200 |
| GET | `/farm/batches/{id}` | farm_staff | Chi tiết, nhật ký, biến động kho, chứng nhận | 200 |
| POST | `/farm/batches` | farm_staff | Tạo lô từ lô canh tác | 201 |
| PUT | `/farm/batches/{id}` | farm_staff | Cập nhật hạn dùng/trạng thái/ghi chú | 200 |
| PATCH | `/farm/batches/{id}/status` | farm_staff | Cập nhật nhanh trạng thái | 200 |
| DELETE | `/farm/batches/{id}` | farm_staff | Hủy lô rỗng, giữ lịch sử truy xuất | 200 |

### GET `/farm/batches/eligible-plots`

Lấy danh sách lô canh tác dùng để tạo lô thu hoạch. `existing_batches` cho biết số lô thu hoạch đã liên kết; endpoint hiện không lọc bỏ lô đã có lô hàng.

### POST `/farm/batches`

Body:

```json
{
  "Ma_lo_canh_tac": 1,
  "Ngay_thu_hoach": "2026-11-26",
  "Han_su_dung": "2026-12-10",
  "So_luong_thu_hoach": 20,
  "Ghi_chu": "Lo thu hoach kiem thu"
}
```

Ngày thu hoạch không được sau ngày hiện tại; hạn dùng phải bằng hoặc sau ngày thu hoạch. Response `201` trả `data.id`, là **batch ID**, khác với `Ma_lo_canh_tac`.

### PUT `/farm/batches/{id}`

```json
{
  "expiry_date": "2026-12-15",
  "status": "Con_hang",
  "notes": "Da kiem tra"
}
```

### PATCH `/farm/batches/{id}/status`

Trạng thái cho phép: `Con_hang`, `Sap_het_han`, `Het_hang`, `Da_huy`.

```json
{
  "status": "Con_hang"
}
```

### DELETE `/farm/batches/{id}`

Chỉ hủy được lô có `So_luong_con_lai` bằng 0. Lô còn tồn kho trả `409 CONFLICT`. Đây là thao tác chuyển trạng thái `Da_huy`, không xóa vật lý dữ liệu truy xuất.

Để chụp minh chứng cả POST và DELETE thành công, chạy POST tạo lô thử nghiệm trong Collection. Request POST tự lưu ID mới vào `batchId` và `emptyBatchId`. Sau đó gọi request `POST xuat huy het lo kiem thu truoc khi DELETE` với số lượng bằng `harvestQuantity` của chính lô vừa tạo; cuối cùng chạy DELETE. Không dùng lô đang có hàng thật để tạo minh chứng.

## Giỏ hàng và đặt đơn FEFO

| Method | Endpoint | Quyền | Mục đích | Thành công |
|---|---|---|---|---|
| GET | `/customer/cart` | customer | Xem giỏ hiện tại | 200 |
| POST | `/customer/cart/items` | customer | Thêm/cộng sản phẩm | 200 |
| PUT | `/customer/cart/items/{productId}` | customer | Đặt lại số lượng | 200 |
| DELETE | `/customer/cart/items/{productId}` | customer | Xóa sản phẩm khỏi giỏ | 200 |
| POST | `/customer/checkout/quote` | customer | Tính tiền hàng và phí ship | 200 |
| POST | `/customer/checkout/orders` | customer | Tạo đơn, phân bổ/trừ kho theo FEFO | 201 |
| GET | `/sales/orders/{orderId}` | sales | Xem chi tiết đơn và allocations theo lô | 200 |
| GET | `/sales/orders` | sales | Danh sách đơn hàng | 200 |
| POST | `/sales/orders/{orderId}/confirm` | sales | Xác nhận đơn | 200 |

Thêm sản phẩm vào giỏ:

```json
{
  "product_id": 1,
  "quantity": 10
}
```

Báo giá:

```json
{
  "address_id": 1
}
```

Tạo đơn COD để kiểm thử trên môi trường local:

```json
{
  "address_id": 1,
  "payment_method": "COD",
  "note": "Kiem thu phan bo FEFO"
}
```

API tạo đơn trả `order_id`. Dùng token sales gọi `GET /sales/orders/{orderId}` để xem mỗi item và danh sách `allocations` gồm `batch_id`, `expiry_date`, `quantity`. So sánh thứ tự hạn dùng và số lượng để chứng minh FEFO.

### Trường hợp không đủ tồn kho

`CartController` và bước định giá checkout kiểm tra lượng hàng khả dụng trước khi cấp phát, nên request mua số lượng lớn thường bị chặn bằng `422` **trước khi** chạy đến `FefoStockService`. Vì vậy không được mô tả một Postman `422` ở endpoint giỏ hàng là bằng chứng chắc chắn rằng exception của `FefoStockService` đã được gọi.

Để Postman kiểm tra trực tiếp `FefoStockService` và Global Error Handling, local/testing có endpoint hỗ trợ:

```http
POST /test/fefo/allocate
Authorization: Bearer <sales-token>
Accept: application/json
Content-Type: application/json
```

```json
{
  "product_id": 1,
  "quantity": 999999
}
```

Endpoint này chỉ được đăng ký khi `APP_ENV` là `local` hoặc `testing`, yêu cầu vai trò `sales`, và gọi thẳng `FefoStockService`. Khi số lượng vượt kho, service ném `ValidationException`; handler trả JSON `422 VALIDATION_ERROR`. Không triển khai endpoint thử nghiệm này trên production. Request phân bổ thành công trả mảng `allocations`; nếu cấu hình hai lô đủ 3 và 7 đơn vị thì gửi quantity `10` để thấy hai dòng theo hạn dùng tăng dần.

Kiểm thử tự động:

```powershell
php artisan test --filter=FefoApiTest
```

`FefoStockServiceTest` cũng kiểm tra thuật toán FEFO độc lập.

## Tạo và tra cứu QR

| Method | Endpoint | Quyền | Mục đích |
|---|---|---|---|
| POST | `/farm/batches/{id}/qr` | farm_staff | Sinh/cập nhật QR cho lô đã có nhật ký thu hoạch |
| GET | `/farm/batches/{id}/qr-print` | farm_staff | Lấy dữ liệu mẫu tem in |
| GET | `/trace/{code}` | Công khai | Tra cứu nguồn gốc bằng mã QR |

Nếu chưa có nhật ký thu hoạch, API tạo QR trả `422 HARVEST_LOG_REQUIRED`. Dùng `qr_code` từ response POST để gọi `/trace/{code}`.

## API nội bộ liên quan

| Method | Endpoint | Quyền | Tình trạng route |
|---|---|---|---|
| POST | `/sales/orders/{orderId}/delivery` | sales | Điều phối giao hàng |
| GET | `/admin/reports/dashboard` | admin | Route đã khai báo nhưng `ReportController` hiện là stub rỗng |
| GET | `/admin/users` | admin | Route đã khai báo nhưng `UserRoleController` hiện là stub rỗng |
| PUT | `/admin/users/{id}/status` | admin | Route đã khai báo nhưng `UserRoleController` hiện là stub rỗng |

Không đưa hai controller stub vào danh sách chức năng hoàn thiện hoặc minh chứng chạy thành công cho đến khi được triển khai.

## Global Error Handling JSON

Lỗi API có cấu trúc envelope thống nhất:

```json
{
  "success": false,
  "message": "Thong bao loi",
  "error_code": "VALIDATION_ERROR",
  "data": null,
  "meta": null,
  "errors": {}
}
```

| Status | Error code | Tình huống kiểm thử |
|---|---|---|
| 401 | `UNAUTHENTICATED` | Thiếu/sai token |
| 403 | `FORBIDDEN` | Sai vai trò/quyền |
| 404 | `NOT_FOUND` | ID hoặc endpoint không tồn tại |
| 409 | `CONFLICT` | Hủy batch còn tồn kho |
| 422 | `VALIDATION_ERROR` | Dữ liệu không hợp lệ |
| 419 | `SESSION_EXPIRED` | CSRF/session hết hạn (stateful request) |
| 500 | `SERVER_ERROR` | Lỗi chưa xử lý; `/test/error-500` chỉ có trong local/testing |

Các request minh họa lỗi nằm trong folder `4. Kich ban bat loi JSON` của Collection.
