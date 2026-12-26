# 0006. Cách gọi ra external service (HTTP, gRPC, RabbitMQ, WebSocket)

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Hỗ trợ những kiểu nào: HTTP, gRPC, RabbitMQ, WebSocket?
- Các bước định nghĩa một lời gọi mới từ đầu đến cuối: config endpoint, client, DTO request/response, map lỗi, timeout/retry, log, test.
- Client đặt ở layer nào, inject vào service thế nào?

Hiện trạng: `gopkg` đã có HTTP client có retry và helper RabbitMQ.

Liên quan: ADR 0005, ADR 0010, ADR 0011

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
