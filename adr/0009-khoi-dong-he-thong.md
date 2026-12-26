# 0009. Cách khởi động hệ thống và từng service

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Khởi động toàn hệ thống theo thứ tự nào (hạ tầng → domain service → gateway)? Local khác docker thế nào?
- Một service khởi động qua những bước nào (load config → connection → DI → listen)?
- Shutdown: xem ADR 0029.

Hiện trạng: `make start` chạy container debug, cần network `docker_stack`. `gm-product/docs/service-ports.md` ghi thứ tự shutdown.

Liên quan: ADR 0010, ADR 0024

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
