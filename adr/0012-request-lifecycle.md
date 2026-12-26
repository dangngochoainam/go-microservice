# 0012. Lifecycle của một request và cách server lắng nghe

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Server listen thế nào (gRPC, HTTP ở gateway, admin listener)?
- Một request đi qua những bước nào từ gateway → interceptor → handler → service → repository → response?

Hiện trạng: Gateway dịch REST sang gRPC bằng grpc-gateway; domain service có gRPC + admin listener.

Liên quan: ADR 0001, ADR 0014

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
