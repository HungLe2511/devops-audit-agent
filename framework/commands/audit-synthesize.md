---
description: Layer 2 — chưng cất logs/raw thành inventory/ cho instance đang active
---

1. Xác nhận instance active: `bash framework/scripts/use-instance.sh`.
2. `python3 framework/scripts/rollup.py` để làm mới `logs/coverage.md`.
3. Invoke subagent `synthesizer` (Task tool) để điền `inventory/01..07` + cập nhật
   `00-overview.md` + đồng bộ `findings/gaps.md`.
4. Tóm tắt: domain nào đã chưng cất, số gap mới.

Chạy sau khi `/audit-collect` đã có dữ liệu. Không xếp hạng rủi ro ở bước này.
