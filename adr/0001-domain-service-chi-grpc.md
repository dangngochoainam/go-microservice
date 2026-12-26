# 0001. Domain service chỉ mở gRPC, HTTP public chỉ qua gm-gateway

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Hiện trạng (theo `CLAUDE.md`): mọi HTTP từ ngoài kết thúc tại `gm-gateway`, gateway dịch REST sang gRPC bằng grpc-gateway. Domain service chỉ có gRPC cho nghiệp vụ cộng một admin listener (`/healthz`, `/readyz`, `/metrics`) không route qua ingress. Traffic service ↔ service chỉ đi gRPC. Lý do đang ghi: cửa HTTP thứ hai sẽ đi vòng qua middleware của gateway, trong đó có allowlist header chống client giả mạo trace ID. Chi tiết: `gm-product/docs/service-ports.md`.

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
