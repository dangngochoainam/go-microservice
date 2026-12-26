# 0022. System code nội bộ (BE, FE)

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Mã dạng số (vd `20001`) hay chuỗi (vd `SUCCESS`)? Quy tắc đánh số theo nhóm?
- Mỗi mã đi kèm message giải thích thế nào? Định nghĩa ở đâu, FE dùng thế nào?

Hiện trạng: `gm-core` có `enum SystemCode` và `apperror/`.

Đã implement ngày 2026-10-11.

Liên quan: ADR 0016, ADR 0021

## Quyết định

Dùng cả hai, định nghĩa một lần trong `enum SystemCode` (`gm-core/proto/common/v1/dto/common.dto.proto`): **tên** giá trị là `reason` (chuỗi, đi giữa các service), **số** là `systemCode` (gateway trả cho client). Đây là một dải chung cho toàn hệ thống, enum là danh sách đầy đủ.

Mã lỗi có 5 chữ số:

| Phần | Ý nghĩa |
|---|---|
| 3 số đầu | Nhóm HTTP status: `400xx`, `404xx`, `500xx`... |
| 2 số cuối `00` | Mã chung của nhóm, ví dụ `NOT_FOUND = 40400` |
| 2 số cuối `01`–`89` | Mã cụ thể, ví dụ `USER_NOT_FOUND = 40401` |
| 2 số cuối `90`–`99` | Lỗi do gateway tự sinh, ví dụ `ROUTE_NOT_FOUND = 40490` |

- Thành công luôn là `SUCCESS = 1`.
- `reason` rỗng hoặc không có trong enum thì `systemCode` = HTTP status × 100, ví dụ service chết trả `50300`.
- Message đi kèm nằm ở sentinel trong `gm-core/apperror`, không nằm trong enum. Message dành cho người đọc; frontend rẽ nhánh theo `systemCode` hoặc `reason`, không so chuỗi message.

**Thêm một mã:** thêm giá trị vào enum → `make gen-proto` → thêm sentinel vào `apperror` → release tag mới của `gm-core` (tăng minor) → `go get` tag đó trong service dùng nó **và trong `gm-gateway`** (ADR 0003).

## Phương án đã cân nhắc

- **Chỉ dùng HTTP status**: không phân biệt được các lỗi cùng status, ví dụ `USER_NOT_FOUND` và `SESSION_NOT_FOUND`.
- **Mỗi service một dải mã riêng**: không cần điều phối, nhưng client phải biết lỗi đến từ service nào.
- **Một enum chung trong `gm-core`** (chọn): không trùng số, sentinel sai tên reason thì không compile.

## Hệ quả

- Tên và số đã phát hành là contract ổn định: không đổi tên, không đổi số, không dùng lại số cũ.
- Gateway chưa nâng `gm-core` lên tag có mã mới thì trả mã chung (HTTP × 100) cho reason mới, nên deploy gateway trước hoặc cùng lúc với service.
- Mã thành công khác `SUCCESS` chưa hỗ trợ, xem `gm-core/NOTES.md`.
