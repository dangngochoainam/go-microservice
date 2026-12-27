# 0019. Định nghĩa và dùng environment/config

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Có những môi trường nào (local, dev, staging, prod)?
- Secret lưu ở đâu, nạp vào thế nào?

Trước quyết định này: YAML nhúng trong `configs/config.go`, ghi đè bằng biến môi trường qua Viper. Password DB có default trong code, không có bước validate, và env của key không có default bị bỏ qua im lặng.

Liên quan: ADR 0010, ADR 0020

## Quyết định

1. **App không biết nguồn config.** Service chỉ dùng struct `Config` nhận qua DI. Ranh giới là `configs.LoadConfig()`; việc đọc nguồn nằm trong `gopkg/confighelper`. Thêm nguồn mới (ví dụ secret manager) thì sửa ở đó.
2. **Nguồn hiện tại:** YAML nhúng làm default, biến môi trường ghi đè, key lồng nhau dùng `__`. File `.env` chỉ phục vụ máy local.
3. **Fail fast.** `main` load và validate config trước mọi việc khác. Lỗi thì process thoát mã khác 0, liệt kê mọi key lỗi theo tên biến môi trường, không in giá trị.
4. **Default chỉ cho tham số tinh chỉnh.** Địa chỉ, tài khoản, origin và secret là bắt buộc.
5. **Secret dùng kiểu `confighelper.Secret`,** in ra `***` qua `fmt`, JSON và zap. Giá trị thật chỉ lấy bằng `.Reveal()` ở `internal/diregistry`.
6. **Không rẽ nhánh theo tên môi trường.** Hành vi khác nhau là một key config; `env` được thay bằng `log_level`.

Chưa quyết, chờ chốt nền tảng deploy: danh sách môi trường, nơi lưu secret, cách đưa secret vào service, xoay vòng secret, workload identity.

## Phương án đã cân nhắc

- **Giữ Viper, sửa `confighelper`** (chọn) — thay đổi ít nhất, giữ nguyên tên biến môi trường. Nhược: dựa vào `ExperimentalBindStruct`, một API thử nghiệm của Viper; nếu nó đổi thì chỉ phải sửa `confighelper`.
- **`koanf`** — ghép nhiều nguồn gọn hơn. Chưa có nguồn thứ hai nên chưa đáng công chuyển.
- **`caarlos0/env`** — chỉ env và struct tag, đơn giản nhất. Phải viết lại toàn bộ khai báo config và default.

## Hệ quả

- Prod thiếu config thì không lên, thay vì âm thầm trỏ về `localhost`.
- Máy local phải khai báo đủ key bắt buộc trong `.env`, và đổi `ENV` thành `LOG_LEVEL`.
- `Secret` chống log nhầm, không chống được code cố ý gọi `.Reveal()` hoặc ép kiểu `string(s)`.
- Field port phải là số nguyên không dấu, vì tag `port` của validator panic với `string`.
