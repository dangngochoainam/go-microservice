# 0021. Xử lý lỗi

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Kiểu lỗi chung, cách wrap lỗi?
- Lỗi chuyển qua biên layer, gRPC, HTTP thế nào? Recover panic ở đâu?

Hiện trạng: `gopkg` có `responsehelper.Error` (trung lập), `gm-core` có `apperror/`.

Đã implement ngày 2026-10-11 (`gopkg`, `gm-core`, `gm-product`, `gm-gateway`).

Liên quan: ADR 0016, ADR 0022

## Quyết định

**Tạo và wrap lỗi**

- Kiểu lỗi chung là `responsehelper.Error{Code, Reason, Message}` trong `gopkg`. `gopkg` chỉ giữ cơ chế, không biết các reason nghiệp vụ của hệ thống.
- Lỗi nghiệp vụ dùng chung là sentinel trong `gm-core/apperror` (`ErrNotFound`, `ErrBadRequest`...).
- Usecase trả sentinel, thêm ngữ cảnh bằng `%w`: `fmt.Errorf("%w: sortBy must be created_at or name", apperror.ErrBadRequest)`.
- Handler chỉ `return nil, err`.

**Qua biên gRPC**

- `grpcmiddlewarehelper.ErrorUnaryServerInterceptor` đổi lỗi sang gRPC status kèm `ErrorInfo{reason, domain}`; `domain` là tên service. Lỗi đã là gRPC status thì giữ nguyên.
- Lỗi context thành `DeadlineExceeded` hoặc `Canceled`. Lỗi không nhận diện được thành `Internal`/`INTERNAL_SERVER_ERROR`.
- Lỗi validate thành `InvalidArgument`, reason `VALIDATION_FAILED`, kèm `BadRequest.field_violations`.

**Qua biên HTTP**

- `gatewaymux.errorHandler` đổi gRPC code sang HTTP status và viết body theo ADR 0016.
- Lỗi 4xx cho message của service đi qua. Lỗi 5xx dùng message cố định, chi tiết chỉ nằm trong log. `reason` vẫn trả cho client ở cả 5xx.

**Panic**

- Service: `RecoveryUnaryServerInterceptor` ở trong cùng, nên panic được đổi thành `Internal` như lỗi thường.
- Gateway: `middleware.Recovery` trả 500, `systemCode` 50090.

## Phương án đã cân nhắc

- **Mỗi handler tự đổi lỗi sang gRPC status**: rõ ràng tại chỗ, nhưng lặp lại và dễ sót.
- **Đặt sentinel nghiệp vụ trong `gopkg`**: ít repo hơn, nhưng thư viện trung lập phải biết nghiệp vụ của hệ thống.
- **Interceptor chung, sentinel trong `gm-core`** (chọn): đổi lỗi ở một chỗ, reason nằm cạnh enum đánh số nó.

## Hệ quả

- Message của lỗi 4xx tới tay client, nên không đưa SQL, host hay chi tiết nội bộ vào đó.
- Lỗi hạ tầng (DB, Redis...) không được bọc bằng sentinel 4xx.
- `gm-core` có một package Go viết tay (`apperror`) và import `gopkg`; chiều ngược lại bị cấm.
- Service mới truyền tên của mình vào `serverhelper.CreateGrpcServer` để có `domain`.
