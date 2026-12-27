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
- Cần ba lệnh kiểm tra, mỗi lệnh chặn một loại lỗi mà cách dùng tag sinh ra. Hiện cả ba chạy tay, và `make breaking` chỉ là cảnh báo.
  - `make release-check` (service): `go.work` che mất việc quên release thư viện hoặc quên nâng version, nên local vẫn chạy còn build deploy thì hỏng. `make verify` build theo code local nên không bắt được; lệnh này build với `GOWORK=off`, chỉ với version đã release.
  - `make check-gen` (`gm-core`): `go get` lấy nguyên trạng code trong tag và không chạy codegen. Sửa `.proto` mà quên generate hoặc quên `git add` thì tag chứa code cũ.
  - `make breaking` (`gm-core`): các service nâng version và deploy ở thời điểm khác nhau, nên contract cũ và mới có thể chạy cùng lúc. Đổi số hay kiểu của field có thể làm bên dùng bản cũ đọc sai hoặc mất dữ liệu mà build không báo lỗi. Lệnh này chỉ xem `.proto`, không bắt được thay đổi breaking trong `gopkg` hay `apperror/`.
- Thêm field vào message mà gateway trả cho client thì phải nâng `gm-core` ở cả `gm-gateway`, nếu không client không thấy field đó.
- `go mod tidy` không dùng `go.work`: service import một package thư viện chưa release thì `make mod` lỗi cho tới khi có tag.
- Khi có CI và production phải siết lại:
  - đưa `check-gen`, `breaking`, `release-check` vào CI, `breaking` thành bước chặn, breaking phải mở `v2`;
  - thêm bot nâng dependency (Renovate hoặc Dependabot);
  - chuyển các repo sang private, kèm `GOPRIVATE`, token chỉ đọc cho CI và BuildKit secret cho Docker build. Version đã bị proxy cache lúc còn public có thể vẫn tải được.
