# 0030. Tổ chức code theo polyrepo, kèm một meta-repo cho workspace

Status: proposed
Ngày: 2026-12-26
Phạm vi: toàn workspace

## Bối cảnh

Hệ thống gồm nhiều service, thư viện dùng chung và frontend. Cần chốt code nằm trong một repo hay nhiều repo, vì điều đó quyết định cách chia sẻ code, release và làm một thay đổi chạm nhiều phần.

Dự án hiện do một người làm, với mục tiêu theo cách làm của hệ thống microservice production, nơi mỗi service có thể thuộc một team và có vòng đời riêng.

Trước đây code đã chia thành nhiều repo, nhưng các repo dùng nhau qua đường dẫn thư mục (`replace => ../gopkg`, `../gm-core`) kèm `vendor/`. Về git là polyrepo, còn khi build thì các repo dính vào nhau như monorepo, nên chịu điểm yếu của cả hai:

- **Không tách rời được:** clone riêng một service thì không build được, vì thiếu các thư mục bên cạnh. CI và Docker build cho từng repo cũng vướng chỗ này.
- **Không build lại được bản cũ một cách chắc chắn:** commit của service không ghi nó dùng bản nào của `gopkg` và `gm-core`, nên khó rollback hay tìm lỗi.
- **Service không tự chọn được version:** mọi service dùng bản thư viện đang có trên máy. Một thay đổi breaking trong `gm-core` làm vỡ cả service không liên quan ở lần build sau.
- **Dễ dùng nhầm code cũ:** sửa thư viện xong phải chạy lại `make mod` ở từng service để cập nhật `vendor/`. Code sinh từ proto không được commit, nên checkout mới còn phải tự generate trước.
- **Tốn công của polyrepo mà không có lợi ích của nó:** một thay đổi xuyên repo vẫn cần nhiều PR, nhưng không có version độc lập như polyrepo, cũng không có một commit ghi lại toàn hệ thống như monorepo.

Vì vậy cần chọn hẳn một kiểu tổ chức và làm đúng theo nó.

ADR này chỉ nói code nằm ở repo nào. Cấu trúc bên trong một service thuộc ADR 0011.

Liên quan: ADR 0002, ADR 0003, ADR 0011, ADR 0027

## Quyết định

Dùng **polyrepo**: mỗi service, thư viện và frontend là một git repo riêng dưới `github.com/dangngochoainam/`. Mỗi repo Go có module chính ở gốc repo.

| Loại | Repo | Vai trò |
|---|---|---|
| Thư viện | `gopkg` | Helper kỹ thuật dùng chung, không chứa nghiệp vụ |
| Contract | `gm-core` | Mọi file `.proto`, code Go sinh ra và danh mục lỗi nghiệp vụ |
| Ingress | `gm-gateway` | Cửa HTTP public duy nhất |
| Domain service | `gm-product`; `gm-order`, `gm-payment`, `gm-inventory` (repo rỗng) | Mỗi service sở hữu một nghiệp vụ, chỉ gRPC |
| Frontend | `gm-web` (repo rỗng) | Giao diện |
| Chưa chốt vai trò | `gm-auth`, `gm-entity` (repo rỗng) | |

Thêm một **meta-repo** `go-microservice` làm thư mục gốc của workspace. Nó chỉ chứa thứ dùng chung khi phát triển: `CLAUDE.md`, `.claude/`, `scripts/`, `adr/`. Các repo con được clone vào bên trong và bị `.gitignore` loại ra; chúng không phải submodule. Meta-repo không có `go.mod`, không có build, và không service nào phụ thuộc vào nó.

Chiều phụ thuộc giữa các repo Go: service → `gm-core` → `gopkg`, và service → `gopkg`. Không có chiều ngược lại, và service không import code của service khác; chúng gọi nhau qua gRPC.

## Phương án đã cân nhắc

- **Polyrepo** (chọn) — ranh giới sở hữu rõ, mỗi repo có version, CI và quyền truy cập riêng / một thay đổi xuyên repo cần nhiều PR và phải release theo thứ tự.
- **Monorepo** — đổi contract và mọi service trong một commit, không cần release thư viện nội bộ, đơn giản hơn cho một người / ranh giới dễ mờ, khi lớn cần công cụ để chỉ build phần bị ảnh hưởng, và không luyện được quy trình release độc lập mà dự án muốn theo.
- **Polyrepo với git submodule** — meta-repo ghi được chính xác commit của từng repo con / mỗi thay đổi ở repo con cần thêm một commit cập nhật con trỏ, thao tác dễ sai. Version dùng chung đã được ghim trong `go.mod`.

## Hệ quả

- Clone riêng một repo Go là build được, không cần các repo bên cạnh.
- Dùng code chung qua version tag; dev xuyên repo bằng `go.work` (ADR 0003).
- Thay đổi xuyên repo đi theo thứ tự `gopkg` → `gm-core` → service, mỗi repo một PR. `scripts/task-start.sh` tạo worktree cùng tên nhánh ở mọi repo của task.
- Không có một commit nào ghi lại trạng thái của toàn hệ thống. Khi deploy phải tự ghi lại version của từng service (ADR 0027).
- Config lặp lại ở từng repo (`Makefile`, `.golangci.yml`, `Dockerfile.debug`) và có thể lệch nhau, đổi thì phải sửa ở mọi repo.
- Quyết định chung cho nhiều repo ghi ở `adr/` của meta-repo; quyết định của riêng một repo ghi trong repo đó.
- Thêm service mới: tạo repo riêng tên `gm-<tên>`, copy từ `gm-product`, và thêm vào bảng trong `CLAUDE.md` của meta-repo.
