# 0018. Chuyển đổi request ⇒ DTO và DTO ⇒ response

Status: proposed
Ngày: 2026-12-05
Phạm vi: toàn workspace

## Bối cảnh

Câu hỏi cần trả lời:

- Copy field từ request vào DTO chỉ lấy đúng field đã định nghĩa, không lấy dư, thế nào?
- Response chỉ trả về field trong response DTO thế nào?
- Converter viết tay hay dùng copy struct?

Hiện trạng: `gopkg` có helper copy struct. `gm-product/CLAUDE.md` có quy tắc converter.

Liên quan: ADR 0011, ADR 0007

## Quyết định

Chọn gì, phát biểu ngắn gọn và rõ ràng.

## Phương án đã cân nhắc

- **A** — ưu / nhược.
- **B** — ưu / nhược.

## Hệ quả

Được gì, mất gì, việc gì phải làm theo hoặc tránh từ giờ.
