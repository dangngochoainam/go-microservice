# 0020. Logging

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Format, level theo từng môi trường?
- Ghi ra đâu: console, file, DB, hệ thống tập trung? Chọn theo env thế nào?
- Log những gì (request/response, trace ID), che dữ liệu nhạy cảm thế nào?

Hiện trạng: `gopkg` có `loghelper`. Mức log do key config `log_level` (`LOG_LEVEL`) quyết định, không theo tên môi trường (ADR 0019).

Liên quan: ADR 0014, ADR 0019

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
