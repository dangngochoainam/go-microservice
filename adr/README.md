# Architecture Decision Records (ADR)

Nơi ghi các quyết định chung cho cả workspace: technical, architecture, rule, convention, non-functional requirement (bảo mật, hiệu năng, observability, vận hành...). Quyết định chỉ thuộc một repo thì ghi trong repo đó; quyết định đang theo đuổi cho một task thì nằm trong `plans/<task>/design.md`.

## Quy ước

- Mỗi quyết định một file: `NNNN-<chủ-đề>.md`, đánh số tăng dần, ví dụ `0001-grpc-only-giua-cac-service.md`.
- Copy `template.md` để bắt đầu.
- `Status`: `proposed | accepted | superseded | deprecated`.
- Không sửa nội dung một quyết định đã `accepted`. Đổi ý thì viết file mới, đặt file cũ thành `superseded by NNNN`.
- Thêm một dòng vào bảng bên dưới mỗi khi tạo file.

## Danh sách

| # | Quyết định | Status | Ngày |
|---|---|---|---|
| [0001](0001-domain-service-chi-grpc.md) | Domain service chỉ mở gRPC, HTTP public chỉ qua gm-gateway | proposed | 2026-12-05 |
| [0002](0002-gm-core-so-huu-proto.md) | gm-core sở hữu mọi file .proto và code sinh ra | proposed | 2026-12-05 |
| [0003](0003-gopkg-gm-core-dung-theo-version-tag.md) | gopkg và gm-core được dùng theo version tag, dev local bằng go.work | proposed | 2026-12-05 |
| [0004](0004-codegen-chi-tren-host-trong-gm-core.md) | Codegen chỉ chạy trên host, chỉ trong gm-core, bằng buf | proposed | 2026-12-05 |
| [0005](0005-giao-tiep-giua-cac-service.md) | Cách các service trong workspace giao tiếp với nhau | proposed | 2026-12-05 |
| [0006](0006-goi-external-service.md) | Cách gọi ra external service (HTTP, gRPC, RabbitMQ, WebSocket) | proposed | 2026-12-05 |
| [0007](0007-data-flow-backend.md) | Data flow phía backend (DB ⇒ API, API ⇒ DB) | proposed | 2026-12-05 |
| [0008](0008-data-flow-frontend.md) | Data flow phía frontend (API ⇒ UI, UI ⇒ API) | proposed | 2026-12-05 |
| [0009](0009-khoi-dong-he-thong.md) | Cách khởi động hệ thống và từng service | proposed | 2026-12-05 |
| [0010](0010-ioc-di.md) | Cách implement IoC / DI | proposed | 2026-12-05 |
| [0011](0011-cau-truc-module.md) | Cấu trúc module: handler/controller, service, repository, model, dto | proposed | 2026-12-05 |
| [0012](0012-request-lifecycle.md) | Lifecycle của một request và cách server lắng nghe | proposed | 2026-12-05 |
| [0013](0013-validate-request.md) | Cách validate request | proposed | 2026-12-05 |
| [0014](0014-middleware-interceptor.md) | Middleware và interceptor | proposed | 2026-12-05 |
| [0015](0015-authentication.md) | Authentication và authorization | proposed | 2026-12-05 |
| [0016](0016-response-format.md) | Format request/response thống nhất cho mọi API | proposed | 2026-12-05 |
| [0017](0017-db-model.md) | Định nghĩa model mapping DB | proposed | 2026-12-05 |
| [0018](0018-dto-mapping.md) | Chuyển đổi request ⇒ DTO và DTO ⇒ response | proposed | 2026-12-05 |
| [0019](0019-environment-config.md) | Định nghĩa và dùng environment/config | proposed | 2026-12-05 |
| [0020](0020-logging.md) | Logging | proposed | 2026-12-05 |
| [0021](0021-error-handling.md) | Xử lý lỗi | proposed | 2026-12-05 |
| [0022](0022-system-code.md) | System code nội bộ (BE, FE) | proposed | 2026-12-05 |
| [0023](0023-scheduler-background-job.md) | Cronjob và background job | proposed | 2026-12-05 |
| [0024](0024-ket-noi-ha-tang.md) | Kết nối DB, Redis, RabbitMQ | proposed | 2026-12-05 |
| [0025](0025-db-migration.md) | Flow migration DB | proposed | 2026-12-05 |
| [0026](0026-code-rule-format-precommit.md) | Rule code, format, pre-commit | proposed | 2026-12-05 |
| [0027](0027-build-deploy.md) | Build, compile, run và deployment | proposed | 2026-12-05 |
| [0028](0028-tao-endpoint-cho-external-service.md) | Tạo endpoint mới cho external service gọi vào (HTTP, gRPC, RabbitMQ, WebSocket) | proposed | 2026-12-05 |
| [0029](0029-graceful-shutdown.md) | Graceful shutdown | proposed | 2026-12-05 |
| [0030](0030-to-chuc-code-polyrepo.md) | Tổ chức code theo polyrepo, kèm một meta-repo cho workspace | proposed | 2026-12-26 |
