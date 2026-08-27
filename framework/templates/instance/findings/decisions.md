# Decisions — nhật ký quyết định kiến trúc (ADR)

Ghi lại **quyết định** và **đánh đổi** theo thời gian — cả quyết định về hệ thống được
audit lẫn quyết định về chính cách audit này. Format ADR nhẹ. Không sửa ADR cũ; nếu đổi ý,
thêm ADR mới với `Status: Superseded by ADR-NNNN` ở cái cũ.

---

## ADR-0001 — Khảo sát ở chế độ read-only, bằng chứng append-only

- **Ngày:** 2026-08-27
- **Status:** Accepted
- **Context:** Cần khảo sát hệ thống đang chạy mà không gây gián đoạn; kết quả phải
  kiểm chứng và so sánh được theo thời gian.
- **Decision:**
  - Mọi check là read-only; lệnh có side-effect phải hỏi người dùng trước (xem `CLAUDE.md`).
  - Output thô lưu ở `logs/raw/`, mỗi lần chạy ghi dòng JSONL vào `logs/checks.jsonl` với `run_id` riêng; hai nơi này append-only.
  - `inventory/` và `findings/` là bản chưng cất, luôn trỏ ngược về `run_id`.
- **Consequences:**
  - (+) Tái lập được, có dấu vết, an toàn để chạy trên prod.
  - (+) So sánh được giữa các lần khảo sát (phát hiện drift).
  - (−) Chậm hơn: một số dữ liệu cần xin quyền thay vì lấy ngay → sinh mục trong `gaps.md`.

---

## ADR-0002 — _(mẫu, xoá hoặc thay khi có quyết định thật)_

- **Ngày:** YYYY-MM-DD
- **Status:** Proposed | Accepted | Superseded by ADR-NNNN
- **Context:** …
- **Decision:** …
- **Consequences:** (+) … (−) …
