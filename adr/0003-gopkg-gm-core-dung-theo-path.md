# 0003. gopkg và gm-core được dùng theo path, không theo version

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Hiện trạng (theo `CLAUDE.md`): mọi `go.mod` của service có `replace ... => ../gopkg` và `../gm-core`. Thay đổi ở thư viện chỉ tới service sau `make mod` (tidy + vendor). Service vendor dependency (`vendor/` gitignore). Dev container phải bind-mount `../gopkg` và `../gm-core`. Code cross-cutting mới thuộc `gopkg`, không thuộc service.

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
