# CLAUDE.md — vận hành framework `devops-audit`

Framework để **khảo sát hạ tầng của một hệ thống đang chạy**, ghi lại bằng chứng tái lập
được, và chưng cất thành inventory / rủi ro / báo cáo.

> **Trước tiên đọc [`CONTRACTS.md`](CONTRACTS.md)** — nó định nghĩa 3 lớp và các artifact
> làm biên giới giữa chúng.

## 0. Topology

```
devops-audit/                 ← git repo, MỞ Claude Code TỪ ĐÂY
├── framework/                ← logic: agents, schemas, scripts. KHÔNG chứa dữ liệu audit.
└── instances/<tên>/          ← dữ liệu 1 lần audit: inventory/ logs/ findings/ reports/
```

- Tạo instance:  `bash framework/scripts/new-instance.sh <tên> "<mô tả>"`
- Chọn instance đang làm việc:  `bash framework/scripts/use-instance.sh <tên>`
  (ghi tên vào `.audit-current`; scripts & agents mặc định đọc từ đó)
- Ghi đè 1 lần:  `AUDIT_ROOT=instances/<tên> bash framework/scripts/checks/<domain>_survey.sh`

Mỗi instance có `.audit-meta.yml` (xem `CONTRACTS.md` §4).

## 1. Nguyên tắc bất biến

1. **Chỉ đọc (read-only).** Không `apply/restart/edit/rm/scale/cordon`, không `docker run`,
   không `kubectl delete/patch/apply/exec`, không sửa file ngoài `instances/<tên>/`.
2. **Lệnh có side-effect → hỏi người dùng trước**, kèm lý do + lệnh cụ thể.
3. **Không tự lấy secret.** Không `cat` file khoá, không in env chứa credential, không
   `kubectl get secret -o yaml`. Chỉ liệt kê tên/metadata.
4. **Mọi quan sát có nguồn.** Mỗi ô trong `inventory/`/`findings/` trỏ về `run_id` trong
   `logs/checks.jsonl` hoặc file `logs/raw/`.
5. **Append-only cho `logs/`.** Không sửa/xoá `checks.jsonl` và `raw/`. Chạy lại = `run_id` mới.
6. **Không đoán.** Không quan sát được → `findings/gaps.md`, không suy diễn kết quả.
7. **Đọc xuôi.** Lớp N chỉ đọc artifact của lớp `< N` + contract. Xem `CONTRACTS.md` §3.

## 2. Ba lớp

| Lớp | Agent | Vào | Ra |
|---|---|---|---|
| 1 collection | `*-surveyor` (systemd, docker, k8s, observability, iac-cicd) | hệ thống | `logs/checks.jsonl` + `logs/raw/` |
| 2 synthesis | `synthesizer` | `logs/**` | `inventory/01..07` |
| 3 insight | `system-profiler` | `inventory/**` + `logs/coverage.md` | `reports/system-overview.md` + append `findings/` |

Networking **không** có surveyor — layer2/3 suy ra từ `ss` (systemd), ports (docker),
ingress/svc (k8s).

Bước phụ trợ (deterministic, không phải LLM):
`python3 framework/scripts/rollup.py [<tên>]` → `logs/coverage.md`
`bash framework/scripts/validate.sh instances/<tên>/logs/checks.jsonl`

## 3. Schema `logs/checks.jsonl`

Nguồn chuẩn: [`schemas/check-entry.schema.json`](schemas/check-entry.schema.json). Một dòng:

```json
{"schema_version":"1.0.0","instance":"acme-prod","ts":"2026-08-27T09:12:04Z",
 "run_id":"20260827T091200Z-48213","host":"web-01.prod.internal","domain":"systemd",
 "check":"failed-units","status":"ok","cmd":"systemctl --failed --no-pager",
 "raw":"logs/raw/systemd/failed-units.txt","summary":"0 failed units"}
```

`status`: `ok` \| `denied` (thiếu quyền) \| `error` \| `skipped` (không có tool) \| `partial`.

## 4. Thêm một check mới

1. Thêm dòng `run_check <domain> <check-slug> <lệnh read-only...>` vào
   `framework/scripts/checks/<domain>_survey.sh`.
2. `check-slug`: duy nhất trong domain, **không đổi giữa các lần** (để so sánh theo thời gian),
   khớp regex `^[a-z0-9][a-z0-9._-]*$`.
3. Domain mới: tạo `<domain>_survey.sh` mới (`source _lib.sh`), thêm `domain` vào enum trong
   `check-entry.schema.json` + bump `SCHEMA_CHECK_ENTRY` (minor) + ghi `CHANGELOG.md`.

`_lib.sh` cung cấp `run_check` (chạy + phân loại + log) và `log_check` (log thủ công).

## 5. Quy ước `inventory/` / `findings/`

- `inventory/*.md`: theo [`schemas/inventory-doc.contract.md`](schemas/inventory-doc.contract.md) —
  khung Purpose / Last updated (ngày + run_id) / Method / Observations (cột `Nguồn` bắt buộc) /
  Open questions / Links.
- `findings/risks.md`: mỗi rủi ro có `ID` (`R-001`…), `Severity` (Low/Med/High/Critical),
  `Evidence` (run_id), `Status` (Open/Mitigated/Accepted/False-positive).
- `findings/gaps.md`: mỗi gap có `Blocker` (quyền/mạng/tool/access), `Next step`, `Status`.
  Gap được lấp → gạch ngang kèm `run_id`, không xoá.
- `findings/decisions.md`: ADR — `Status` (Proposed/Accepted/Superseded), `Context`, `Decision`, `Consequences`.
- `reports/system-overview.md`: theo [`schemas/report.contract.md`](schemas/report.contract.md).

## 6. Chạy

```bash
# từ repo root
bash framework/scripts/new-instance.sh acme-prod "Acme production K8s"
bash framework/scripts/checks/systemd_survey.sh      # tự tìm instance qua .audit-current
bash framework/scripts/checks/docker_survey.sh
bash framework/scripts/checks/k8s_survey.sh
bash framework/scripts/validate.sh instances/acme-prod/logs/checks.jsonl
python3 framework/scripts/rollup.py acme-prod
# rồi: invoke agent synthesizer, sau đó system-profiler
```

Script không bao giờ `exit 1` giữa chừng vì một check lỗi — check lỗi được ghi
`status=denied|error|skipped|partial` rồi chạy tiếp.
