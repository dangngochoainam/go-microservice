# 0005. Cách các service trong workspace giao tiếp với nhau

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Có bao nhiêu kiểu giao tiếp được phép (gRPC đồng bộ, message queue bất đồng bộ, event...)? Khi nào dùng kiểu nào?
- Một service gọi service khác trong workspace thế nào: client đặt ở đâu, địa chỉ lấy từ đâu, timeout, retry?
- Truyền context (trace ID, identity) qua lời gọi thế nào?

Hiện trạng: ADR 0001 chốt traffic service ↔ service chỉ đi gRPC. `gopkg` đã có helper RabbitMQ.

Liên quan: ADR 0001, ADR 0006

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
