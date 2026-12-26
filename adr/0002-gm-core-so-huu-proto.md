# 0002. gm-core sở hữu mọi file .proto và code sinh ra

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Hiện trạng (theo `CLAUDE.md`): không service nào tự định nghĩa hay generate protobuf. `gm-core` chứa `proto/<service>/v<n>/{dto,service}/`, sinh Go vào `application/` (được commit), và danh mục lỗi nghiệp vụ (`SystemCode`, `apperror/`). `dto` và `service` tách thành hai proto package để caller chỉ dựng message không kéo theo gRPC runtime. Breaking change theo chính sách ở ADR 0003. `gm-core` import `gopkg`, không bao giờ ngược lại.

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
