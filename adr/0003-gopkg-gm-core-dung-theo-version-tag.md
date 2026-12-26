# 0003. gopkg và gm-core được dùng theo version tag, dev local bằng go.work

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Ban đầu mọi `go.mod` dùng `replace ... => ../gopkg` và `../gm-core`, kèm `vendor/`. Cách đó làm commit của service không ghi lại nó dùng bản thư viện nào, clone riêng một repo không build được, và mọi service buộc phải dùng cùng một bản thư viện.

## Quyết định

- `gopkg` và `gm-core` phát hành bằng git tag semver, bắt đầu từ `v0.1.0`. Consumer ghim tag trong `go.mod`, không `replace` sang repo khác.
- Dev xuyên repo dùng `go.work` sinh trong `worktrees/<task>/`, không commit.
- Bỏ `vendor/`.
- Code Go sinh từ proto được commit trong `gm-core`, vì tag phải chứa nó.
- Còn `v0.x` thì được phép breaking, bắt buộc tăng minor. Từ `v1` hoặc khi có production thì phải mở `proto/<service>/v2/`.
- Tag đã push là bất biến.

## Phương án đã cân nhắc

- **`replace` theo path + vendor** — sửa là dùng được, không cần release / không tái lập được build, không tách repo được.
- **Version tag + `go.work`** (chọn) — build tái lập được, mỗi service tự nâng / thêm bước release, service có thể tụt lại ở bản cũ.
- **Monorepo** — đổi proto và service trong một commit / bỏ mất ranh giới repo độc lập mà workspace muốn theo.

## Hệ quả

- Release theo thứ tự `gopkg` → `gm-core` → service.
- `make verify` build theo code local; `make release-check` (`GOWORK=off`) mới chứng minh service build được với version đã release.
- `make check-gen` và `make breaking` hiện chạy tay, và `make breaking` chỉ là cảnh báo.
- Khi có CI và production phải siết lại:
  - đưa `check-gen`, `breaking`, `release-check` vào CI, `breaking` thành bước chặn, breaking phải mở `v2`;
  - thêm bot nâng dependency (Renovate hoặc Dependabot);
  - chuyển các repo sang private, kèm `GOPRIVATE`, token chỉ đọc cho CI và BuildKit secret cho Docker build. Version đã bị proxy cache lúc còn public có thể vẫn tải được.
