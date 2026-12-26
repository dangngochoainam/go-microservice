# 0028. Tạo endpoint mới cho external service gọi vào (HTTP, gRPC, RabbitMQ, WebSocket)

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Hệ thống mở những cửa nào cho bên ngoài gọi vào: HTTP, gRPC, consumer RabbitMQ, WebSocket? Mỗi cửa nằm ở gateway hay ở domain service?
- Các bước tạo một endpoint mới từ đầu đến cuối cho từng loại: định nghĩa contract (proto, message schema), generate, đăng ký route/handler/consumer, validate, auth, gọi service, map response/lỗi, log, test.
- Lifecycle của endpoint đó khi nhận request, khác gì với request từ FE?

Hiện trạng: HTTP public chỉ mở ở `gm-gateway` và route sinh từ annotation `google.api.http` trong proto ở `gm-core`. Domain service chỉ mở gRPC nội bộ. Chưa có consumer RabbitMQ hay WebSocket nào.

Liên quan: ADR 0001, ADR 0002, ADR 0006, ADR 0012, ADR 0014, ADR 0015

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
