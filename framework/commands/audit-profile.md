---
description: Layer 3 — tạo reports/system-overview.md + findings cho instance đang active
---

1. Xác nhận instance active: `bash framework/scripts/use-instance.sh`.
2. `python3 framework/scripts/rollup.py` để `logs/coverage.md` mới nhất.
3. Invoke subagent `system-profiler` (Task tool) để:
   - áp bộ 7 lăng kính lên `inventory/`
   - viết `reports/system-overview.md` (6 mục theo `report.contract.md`)
   - append `findings/risks.md` + `findings/gaps.md`
   - cập nhật prose "Tổng quan" trong `inventory/00-overview.md`
4. Tóm tắt: số rủi ro theo severity, số điểm mù, độ phủ.

Chạy sau `/audit-synthesize`. Mọi khẳng định phải truy về run_id.
