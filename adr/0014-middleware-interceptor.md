# 0014. Middleware và interceptor

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Cần những middleware nào: request ID/trace, CORS, logging request-response, authentication, validate, recover/xử lý lỗi toàn app, rate limit (tuỳ chọn)?
- Đặt ở gateway hay ở service? Thứ tự chạy ra sao?

Hiện trạng: `gopkg` có gRPC middleware. Gateway có allowlist header chống giả mạo trace ID.

Liên quan: ADR 0012, ADR 0013, ADR 0015, ADR 0021

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
