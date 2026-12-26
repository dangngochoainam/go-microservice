# 0016. Format request/response thống nhất cho mọi API

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Cấu trúc response chung: data, `systemCode`, message, meta/pagination?
- Response thành công và response lỗi khác nhau thế nào?

Trước đây lỗi nghiệp vụ trả HTTP 200 kèm `status_code: "REJECT"` trong body, nên retry, metric, alert 5xx và `fetch().ok` đều coi lỗi là thành công. Mỗi response proto còn phải lặp lại 5 field envelope.

Đã implement ngày 2026-10-11 (`gm-gateway/internal/gatewaymux`, `gm-gateway/internal/apierror`).

Liên quan: ADR 0021, ADR 0022

## Quyết định

Thành công hay thất bại nằm ở transport: HTTP status với client, gRPC status giữa các service. Proto chỉ mang dữ liệu. `gm-gateway` là nơi duy nhất tạo lớp bọc JSON:

```json
// 2xx
{ "isSuccess": true, "systemCode": 1, "data": { "products": [], "pagination": { "hasNext": false, "nextCursor": "" } } }

// lỗi, HTTP status vẫn đúng (400, 404, 500...)
{ "isSuccess": false, "systemCode": 40001,
  "error": { "code": 400, "status": "INVALID_ARGUMENT", "message": "...", "reason": "VALIDATION_FAILED",
             "requestId": "...", "fieldViolations": [ { "field": "products[0].code", "description": "value is required" } ] } }
```

- `data` là message proto của RPC. Pagination là field của message đó, không phải field của lớp bọc.
- `error` theo Google AIP-193, rút gọn. `code` là HTTP status, `status` là tên mã lỗi. `reason`, `requestId`, `fieldViolations` bị bỏ khi rỗng.
- Mọi key là lowerCamelCase, kể cả đường dẫn trong `fieldViolations[].field`, để frontend gắn lỗi vào đúng ô input. Giữa các service vẫn dùng tên proto.
- Request ID nằm trong header `X-Request-ID` của mọi response.
- Chỉ áp dụng cho RPC unary trả JSON. Redirect, `google.api.HttpBody` và streaming chưa hỗ trợ. Request bị client hủy (499) không có body.

## Phương án đã cân nhắc

- **Envelope trong proto, luôn trả HTTP 200** (cách cũ): client chỉ đọc body, nhưng công cụ hạ tầng không thấy lỗi và service gọi service phải tự soi body.
- **Không bọc gì khi thành công**: đúng chuẩn grpc-gateway nhất, là bản đầu của task. Bỏ vì frontend cần `isSuccess` và `systemCode` ở một chỗ cố định cho mọi response.
- **Gateway bọc** (chọn): client có một shape thống nhất, HTTP status vẫn đúng, proto và gRPC nội bộ vẫn sạch.

## Hệ quả

- Service không tự dựng JSON hay thêm field envelope vào proto.
- Lỗi mới sinh ra trong gateway phải đi qua `apierror.Write`.
- Đổi tên hay kiểu của field trong lớp bọc là breaking với mọi client.
- API đầu tiên trả file, redirect hoặc stream cần thiết kế riêng.
