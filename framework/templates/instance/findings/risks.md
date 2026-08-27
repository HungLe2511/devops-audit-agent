# Risks — rủi ro phát hiện khi khảo sát

Mỗi rủi ro phải có **bằng chứng** (run_id / file raw). Không phỏng đoán chung chung.
Nếu chưa đủ bằng chứng để khẳng định → để ở `gaps.md` cho tới khi xác nhận.

**Severity:** `Critical` (mất dữ liệu / sự cố toàn hệ thống sắp xảy ra) ·
`High` · `Medium` · `Low` (vệ sinh vận hành).

**Status:** `Open` · `Mitigated` · `Accepted` (người dùng chấp nhận, ghi lý do) · `False-positive`.

| ID | Severity | Tiêu đề | Khu vực | Status | Evidence |
|---|---|---|---|---|---|
| R-000 | Medium | _(ví dụ)_ Image dùng tag `latest`, không pin digest | docker | Open | run_id `—` |

## Chi tiết

### R-000 — _(ví dụ, xoá khi có mục thật)_

- **Severity:** Medium
- **Khu vực:** compute-docker
- **Quan sát:** container `web` chạy `nginx:latest`; `logs/raw/docker/images.txt` run_id `—`.
- **Vì sao là rủi ro:** rebuild/khởi động lại có thể kéo image khác → hành vi không tái lập,
  khó rollback, có thể kéo cả lỗ hổng mới.
- **Đề xuất:** pin theo digest (`nginx@sha256:…`) hoặc tag phiên bản cố định; theo dõi update qua CI.
- **Status:** Open.
- **Liên quan:** [../inventory/02-compute-docker.md](../inventory/02-compute-docker.md)
