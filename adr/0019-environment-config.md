# 0019. Định nghĩa và dùng environment/config

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Có những môi trường nào (local, dev, staging, prod)?
- Secret lưu ở đâu, nạp vào thế nào?

Hiện trạng: YAML nhúng trong `configs/config.go`, ghi đè bằng biến môi trường qua Viper, key lồng nhau dùng `__`. Mỗi service có `.env.example`.

Liên quan: ADR 0020

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
