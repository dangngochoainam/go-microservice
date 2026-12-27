# CLAUDE.md

File này hướng dẫn Claude Code (claude.ai/code) khi làm việc với code trong workspace này.

## Workspace này là gì

`go-microservice/` **không** phải một repo duy nhất. Đây là workspace gồm các thư mục ngang hàng, mỗi thư mục là một git repo, một Go module và một remote GitHub riêng dưới `github.com/dangngochoainam/`. Root là một meta-repo (`github.com/dangngochoainam/go-microservice`): chỉ chứa `CLAUDE.md`, `.claude/`, `scripts/` và `adr/`, còn các repo con bị `.gitignore` loại ra (`gopkg/`, `gm-*/`) chứ không phải submodule. Không có `go.mod` ở root, không có build ở mức workspace.

| Thư mục | Module / vai trò | Trạng thái |
|---|---|---|
| `gopkg/` | `github.com/dangngochoainam/gopkg` — thư viện helper dùng chung cho mọi service | đã có code, đã có commit |
| `gm-core/` | `github.com/dangngochoainam/gm-core` — contract protobuf dùng chung: mọi file `.proto` và package Go sinh ra cho mọi service, cộng danh mục lỗi nghiệp vụ (`enum SystemCode`, `apperror/`) | đã có code (library, không phải service) |
| `gm-gateway/` | Ingress HTTP duy nhất: grpc-gateway fan-out xuống các domain service qua gRPC | đã có code |
| `gm-product/` | Domain service đầu tiên, chỉ gRPC. **Bản tham chiếu** khi dựng domain service mới | đã có code |
| `gm-order/`, `gm-payment/`, `gm-inventory/` | Domain service, chỉ gRPC | repo rỗng |
| `gm-auth/`, `gm-entity/` | repo rỗng, vai trò chưa chốt | repo rỗng |
| `gm-web/` | Frontend | repo rỗng |

`gopkg`, `gm-core`, `gm-gateway` và `gm-product` đã có code; các repo còn lại mới có commit `init` trên nhánh `master`. Repo rỗng là scaffold: dựng domain service mới thì copy `gm-product`, dựng ingress thì copy `gm-gateway`, rồi cắt bớt phần không dùng.

## Kiến trúc mục tiêu

Mọi HTTP từ bên ngoài kết thúc tại `gm-gateway`. Gateway dịch REST sang gRPC qua grpc-gateway rồi forward xuống domain service sở hữu nghiệp vụ đó. Traffic giữa các service chỉ đi bằng gRPC, không bao giờ bằng HTTP.

```
browser / client ──HTTP──> gm-gateway ──gRPC──> gm-product / gm-order / gm-payment / gm-inventory / gm-core
                                          └────gRPC────┘  (service ↔ service)
```

**Domain service không mở cửa HTTP public.** Hình dạng bắt buộc, `gm-product` là bản tham chiếu: **traffic nghiệp vụ trên gRPC, cộng một admin listener** mang `/healthz`, `/readyz` và `/metrics` cho kubelet và Prometheus, không bao giờ route qua ingress. Không grpc-gateway mux in-process, không CORS wrapper, không self-dial qua loopback. Các lời gọi `Register<Service>ServiceHandler` chỉ nằm ở repo gateway, mỗi downstream service một lời gọi.

Lý do: một cửa HTTP thứ hai vào domain service sẽ đi vòng qua mọi middleware của gateway, trong đó có allowlist header giữ cho client không tự giả mạo trace ID của mình — thứ mà các service đang tin từ gRPC metadata. `gm-product/docs/service-ports.md` ghi đầy đủ lý do và thứ tự shutdown đi kèm; đọc và copy cả hai khi dựng `gm-order`, `gm-payment` hay `gm-inventory`.

Hệ quả cho file `.proto`: annotation `google.api.http` chỉ có ý nghĩa với process nào chạy gateway mux. Giữ annotation trên service proto để gateway sinh route từ đó, và chia sẻ các package Go sinh ra trong `gm-core/application/` giữa gateway và service sở hữu. Việc chia sẻ đó chính là lý do `gm-core` tồn tại — xem bên dưới.

## Quy tắc xuyên repo

**`gopkg` và `gm-core` được dùng theo version tag.** Mọi `go.mod` ghim một git tag semver (`require github.com/dangngochoainam/gopkg v0.1.0`), không `replace` sang repo khác, không `vendor/`. Hệ quả:

- Clone riêng một repo là build được. Mỗi service tự chọn lúc nâng version thư viện.
- Dev xuyên repo dùng `worktrees/<task>/go.work` do `scripts/task-start.sh` sinh: sửa `gopkg` hoặc `gm-core` thì service thấy ngay, không cần release. Checkout gốc không có `go.work` nên luôn build theo tag. Không commit `go.work`.
- `make verify` trong worktree build theo code local. `make release-check` trong service build với `GOWORK=off`, chạy trước khi merge.
- Module con không nằm trong `go.work` (`gm-core/tools`, `gm-product/db/golang-migrate/loader`) phải build với `GOWORK=off`; Makefile và `shmake` đã làm sẵn.
- Dev container mount thư mục cha của repo vào `/work`, nên thấy `go.work` khi chạy từ worktree.
- Trước khi thêm helper vào một service, đọc `gopkg/README.md` — logging, gRPC middleware, HTTP client có retry, RabbitMQ, Redis, Mongo, GORM, JWT, cursor pagination, copy struct và kiểu lỗi trung lập (`responsehelper.Error`) đều đã có sẵn ở đó. Code cross-cutting mới thuộc về `gopkg`, không thuộc về service.

**`gm-core` sở hữu mọi file `.proto` và mọi package Go sinh ra từ chúng.** Không service nào tự định nghĩa hay tự generate code protobuf.

`gm-core` import `gopkg` (cho `apperror/`), không bao giờ ngược lại: `gopkg` là thư viện trung lập, không biết reason hay systemCode của hệ thống.

Mỗi service một thư mục cho mỗi version, chia thành `dto` và `service`, và đường dẫn thư mục trùng với proto package:

```
gm-core/proto/product/v1/dto/product.dto.proto          package product.v1.dto       messages
gm-core/proto/product/v1/service/product.service.proto  package product.v1.service   service ProductService
gm-core/third_party/                                    vendored google/api + buf/validate, never generated
gm-core/application/product/v1/dto/                     generated Go, imported as productdtov1 (committed)
gm-core/application/product/v1/service/                 generated Go, imported as productsvcv1 (committed)
```

`dto` và `service` là hai proto package tách rời một cách có chủ đích: hai file trong cùng một proto package buộc phải chung `go_package`, nên không cách nào khác cho ra hai Go package thật sự. Caller chỉ dựng message thì import `dto` mà không kéo theo gRPC runtime.

Khi `gm-core` còn `v0.x` và chưa có service nào chạy production, thay đổi breaking được sửa thẳng trong `v1` và phải tăng **minor**. Từ khi lên `v1` hoặc có production thì phải mở `proto/product/v2/` bên cạnh `v1`; cả hai đều generate, nên các service migrate độc lập. Chi tiết và bảng đặt tên đầy đủ nằm trong `gm-core/CLAUDE.md`.

**Mỗi repo có CLAUDE.md riêng.** `gm-product/CLAUDE.md` giữ quy tắc layer/DI/converter cho domain service, `gm-gateway/CLAUDE.md` cho ingress, `gm-core/CLAUDE.md` cho contract protobuf, `gopkg/CLAUDE.md` cho package helper. Đọc file của repo đang sửa thay vì nhân bản quy tắc của nó vào đây.

## Toolchain

Mọi module đều khai báo **go 1.24.0**, không module nào có dòng `toolchain`, và dev container là `golang:1.24-alpine`. Giữ dòng `go` đồng bộ giữa `gopkg/go.mod`, `gm-core/go.mod`, `gm-gateway/go.mod`, `gm-product/go.mod` và `gm-product/db/golang-migrate/loader/go.mod`.

Go trên host cần từ 1.24.0 trở lên. Bản cũ hơn vẫn build được ở terminal nhờ `GOTOOLCHAIN=auto`, nhưng `gopls` trong editor sẽ báo `go.work requires go >= 1.24.0`, vì nó gọi Go với `GO111MODULE=auto` và chế độ này không tự chuyển toolchain.

**Codegen là việc chạy phía host, và chỉ diễn ra trong `gm-core`.** Máy chỉ cần có Go, không cài thêm gì: `buf` và ba code generator được pin bằng tool directive trong `gm-core/tools/go.mod`, và `make gen-proto` tự build chúng vào `gm-core/bin/` nếu còn thiếu. Không chỗ nào cần protoc, và sau lần bootstrap đầu tiên thì generate không cần mạng. Dev image của service (`gm-product/Dockerfile.debug`, `gm-gateway/Dockerfile.debug`) chỉ mang thứ để chạy và debug service: Atlas, Delve, CompileDaemon. Không service nào có target `gen-proto`, vì không bao giờ generate gì vào repo service.

## Lệnh

Chạy các lệnh này từ bên trong repo tương ứng.

```bash
# mọi repo Go (gopkg, gm-core, gm-gateway, gm-product)
make fmt          # sửa format: gofmt + goimports
make lint         # golangci-lint v2.14.0, config ở .golangci.yml — lint toàn repo
make build        # go build ./...
make verify       # lint + build, không chạy test
make test         # go test ./... — unit test, không tag

# gopkg
make test-pkg PKG=loghelper    # một package
go test ./loghelper/... -run TestName

# một service (gm-product, gm-gateway, và mọi thứ derive từ chúng)
make start        # docker compose up container debug
make attach       # vào shell của container; mọi lệnh dưới đây chạy bên trong
make mod          # go mod tidy  — sau khi đổi go.mod
make release-check # build với GOWORK=off, chỉ với các tag trong go.mod — trước khi merge
make run          # go run ./cmd/server/main.go
make run-watch    # CompileDaemon rebuild + Delve trên :2302

# gm-core (contract protobuf dùng chung)
make tools        # build bin/buf + 3 plugin từ tools/ — gen-proto tự gọi nếu thiếu
make gen-proto    # buf generate proto -> application/<service>/v<n>/{dto,service}/
make check-gen    # lỗi nếu code sinh ra lệch khỏi .proto hoặc chưa git add
make breaking     # so proto với tag gần nhất, hoặc AGAINST=<ref>
make mod          # go mod tidy
```

golangci-lint cần go >= 1.26 nên chạy qua `go run ...@v2.14.0`; `GOTOOLCHAIN=auto` tự tải go1.26 chỉ để build linter, các module vẫn giữ `go 1.24.0`.

`make start` cần một Docker network external tên `docker_stack` có PostgreSQL truy cập được qua host `postgres:5432`. Tạo bằng `docker network create docker_stack` nếu chưa có.

Map port phía host:

| Container | Host → trong container | Ghi chú |
|---|---|---|
| `gm-product` | `50060` → `50050` (gRPC), `2302` → `2302` (Delve) | admin port `50051` cố ý không publish — probe và `/metrics` chỉ gọi từ bên trong, qua `make attach` |
| `gm-gateway` | `50061` → `50051` (HTTP public), `2302` → `2302` (Delve) | cửa HTTP duy nhất ra ngoài |

Hai container cùng map Delve `2302`, nên chỉ chạy debug một service tại một thời điểm, hoặc đổi port phía host trước khi `make start` cả hai.

## Quy trình proto

Mọi bước dưới đây diễn ra trong `gm-core`, bất kể bạn bắt đầu từ repo nào.

1. Sửa `gm-core/proto/<service>/v<n>/dto/<service>.dto.proto` (message) hoặc `service/<service>.service.proto` (rpc).
2. `make gen-proto` trong `gm-core`, chạy trên host. Không nơi nào khác có target này.
3. Cập nhật handler trong `internal/api/` của service, và lời gọi `Register<Service>ServiceHandler` trong `gm-gateway/cmd/server/main.go` nếu route có thay đổi. `go.work` của task làm code mới thấy được ngay.
4. Commit `.proto` cùng code sinh ra trong `application/`, rồi release theo mục dưới.

`gm-core` generate bằng `buf`, không phải protoc, và là repo duy nhất generate bất cứ thứ gì. Dev image của service không mang công cụ codegen nào, nên hãy chạy `make gen-proto` từ shell host trong `gm-core`, còn service nhận code qua `go.work` hoặc tag. Xem `gm-core/NOTES.md` để biết những gì còn đang hoãn.

## Release thư viện

Áp dụng cho `gopkg` và `gm-core`. Đổi cả hai thì release `gopkg` trước, rồi `gm-core`, rồi các service.

1. Mở PR thư viện. Với `gm-core`, chạy `make check-gen` và `make breaking` trước khi merge.
2. Merge, rồi gắn tag trên commit đã merge của `master` và push tag. Breaking hoặc tính năng mới thì tăng minor, chỉ sửa lỗi thì tăng patch.
3. Trong service cần bản mới: `go get github.com/dangngochoainam/<repo>@<tag>`, `make mod`, `make release-check`, rồi merge PR service.

Tag đã push thì không move, không xóa rồi tạo lại, vì `proxy.golang.org` đã cache nó. Tag sai thì phát hành tag mới. Các repo đang public cho tiện giai đoạn học; khi lên production phải chuyển sang private (xem ADR 0003).

## Quy trình database

Chỉ service nào có database mới có thư mục `db/`; hiện tại là `gm-product`. Gateway stateless, không bao giờ mở connection. Đường dẫn dưới đây tính từ gốc repo service.

Schema sinh ra từ struct entity của GORM, không viết SQL tay. Atlas diff entity với database đang chạy.

1. Sửa hoặc thêm struct trong `db/entities/`.
2. Đăng ký entity mới trong `db/golang-migrate/loader/main.go`.
3. `cd db/golang-migrate && ./shmake build` (build lại binary loader — bắt buộc sau khi đổi entity).
4. `./shmake diff <migration_name>` rồi review `migrations/`.
5. `./shmake apply`.

`db/golang-migrate/loader/` là một **Go module riêng**, tách khỏi service. Credential lấy từ `export-env.local.sh`, file này không commit.

## Cấu hình

Config là một khối YAML nhúng trong `configs/config.go` làm giá trị mặc định, ghi đè bằng biến môi trường qua Viper. Key lồng nhau dùng `__` làm dấu phân cách: `database_postgres.host` tương ứng `DATABASE_POSTGRES__HOST`. Copy `.env.example` thành `.env` cho từng service — bắt buộc, không phải tùy chọn: default trong `gm-product/configs/config.go` đang ghi số port phía host (`grpc_port: 50060`), còn port thật trong container là `50050` và chỉ đến từ `.env`.

Quy tắc khi thêm key, lý do ở ADR 0019:

- App chỉ dùng struct `Config` nhận qua DI. Đọc env, file hay SDK là việc của `gopkg/confighelper`; không gọi `os.Getenv` ở nơi khác.
- Default chỉ cho tham số tinh chỉnh (timeout, retry, port lắng nghe). Địa chỉ, tài khoản và secret không có default, gắn `validate:"required"`.
- Secret khai báo kiểu `confighelper.Secret`, chỉ `.Reveal()` ở `internal/diregistry`.
- Không rẽ nhánh theo tên môi trường. Cần hành vi khác nhau thì thêm một key config, như `log_level`.
