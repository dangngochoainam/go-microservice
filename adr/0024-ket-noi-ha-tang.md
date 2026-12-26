# 0024. Kết nối DB, Redis, RabbitMQ

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Tạo connection ở đâu, cấu hình pool thế nào?
- Health check (`/readyz`) và đóng connection khi shutdown?

Hiện trạng: `gopkg` có helper GORM, Mongo, Redis, RabbitMQ.

Liên quan: ADR 0009, ADR 0010

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
