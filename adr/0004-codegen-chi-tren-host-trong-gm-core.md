# 0004. Codegen chỉ chạy trên host, chỉ trong gm-core, bằng buf

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Hiện trạng (theo `CLAUDE.md`): `buf` và các plugin được pin bằng tool directive trong `gm-core/tools/go.mod`, `make gen-proto` tự build vào `gm-core/bin/`. Không cần protoc, không cần mạng sau lần bootstrap đầu. Dev image của service chỉ mang công cụ chạy/debug (Atlas, Delve, CompileDaemon), không service nào có target `gen-proto`.

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
