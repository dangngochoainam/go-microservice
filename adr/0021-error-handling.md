# 0021. Xử lý lỗi

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Kiểu lỗi chung, cách wrap lỗi?
- Lỗi chuyển qua biên layer, gRPC, HTTP thế nào? Recover panic ở đâu?

Hiện trạng: `gopkg` có `responsehelper.Error` (trung lập), `gm-core` có `apperror/`.

Liên quan: ADR 0016, ADR 0022

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
