# 0025. Flow migration DB

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Migration chạy lúc nào khi deploy, ai chạy? Rollback thế nào?

Hiện trạng: Schema sinh từ entity GORM, Atlas diff với DB đang chạy, chạy qua `db/golang-migrate/shmake`.

Liên quan: ADR 0017, ADR 0027

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
