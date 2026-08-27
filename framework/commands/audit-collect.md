---
description: Layer 1 — chạy khảo sát một domain vào instance đang active
argument-hint: "systemd|docker|k8s|observability|iac-cicd|all"
---

Mục tiêu: `$ARGUMENTS` (mặc định `all` nếu trống).

1. Xác nhận instance active: `bash framework/scripts/use-instance.sh`.
2. Với mục tiêu đã chọn, **invoke subagent tương ứng** (Task tool):
   - `systemd` → `systemd-surveyor`
   - `docker` → `docker-surveyor`
   - `k8s` → `k8s-surveyor`
   - `observability` → `observability-surveyor`
   - `iac-cicd` → `iac-cicd-surveyor`
   - `all` → lần lượt cả 5 (có thể chạy song song nếu không phụ thuộc nhau).
3. Sau khi xong: `bash framework/scripts/validate.sh instances/<tên>/logs/checks.jsonl`
   và `python3 framework/scripts/rollup.py`.
4. Tóm tắt cho người dùng: mỗi domain bao nhiêu check ok/denied/error, gap ứng viên.

KHÔNG tự điền inventory — đó là `/audit-synthesize`.
