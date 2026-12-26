# 0029. Graceful shutdown

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Nhận tín hiệu nào (SIGTERM, SIGINT) và xử lý ở đâu?
- Dừng theo thứ tự nào: readiness, listener (gRPC, HTTP, admin), consumer RabbitMQ, WebSocket, cronjob/background job, connection DB/Redis/RabbitMQ?
- Request và job đang chạy dở được chờ bao lâu (drain, timeout)? Hết thời gian thì làm gì?
- Gateway và domain service có cùng quy trình không?

Hiện trạng: `gm-product/docs/service-ports.md` ghi thứ tự: `readyz` fail trước, chờ `shutdown_drain_delay`, dừng gRPC, admin listener dừng cuối; `terminationGracePeriodSeconds` phải lớn hơn `shutdown_drain_delay + shutdown_timeout`. `serverhelper.HandleGracefulShutdownServer` trong `gopkg` không còn được `gm-product` dùng vì dừng HTTP trước gRPC và không có hook readiness.

Liên quan: ADR 0009, ADR 0023, ADR 0024, ADR 0027

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
