# Gaps — chỗ chưa quan sát được

Mỗi mục = một điều ta **muốn biết nhưng chưa quan sát được**. Không phải rủi ro (rủi ro →
`risks.md`), không phải chưa làm vì lười (cứ làm đi). Gap là do **thiếu quyền / thiếu
truy cập / thiếu tool / thiếu thông tin từ người dùng**.

Khi một gap được lấp: chuyển sang `~~gạch ngang~~` kèm run_id đã lấp, không xoá.

| ID | Khu vực | Điều chưa biết | Blocker | Next step | Ngày mở |
|---|---|---|---|---|---|
| G-000 | _(ví dụ)_ | Không thấy PID sau cổng 5432 | `ss -tlnp` cần root | Xin quyền chạy `sudo ss -tlnp` hoặc kiểm qua `lsof` | 2026-08-27 |

## Chi tiết

### G-000 — _(ví dụ, xoá khi có mục thật)_

- **Khu vực:** networking / systemd
- **Muốn biết:** process nào đang nghe `:5432`, có phải Postgres nội bộ không.
- **Đã thử:** `ss -tln` (thấy cổng, không thấy process) — run_id `—`.
- **Blocker:** cần root để đọc `/proc/<pid>`.
- **Next step:** hỏi người dùng quyền `sudo`, hoặc chạy `docker ps` xem có map cổng.
- **Trạng thái:** Open.
