# devops-audit

Framework khảo sát hạ tầng theo hướng agent. **Logic tách khỏi dữ liệu**: `framework/`
tái dùng được cho nhiều hệ thống; mỗi lần audit là một thư mục dưới `instances/`.

## Cài đặt

Mở Claude Code **từ thư mục repo này** (`devops-audit/`). Không cần thêm gì —
`.claude/agents` và `.claude/commands` là symlink trỏ vào `framework/`.

Yêu cầu tool trên máy chạy: `bash`, `jq`, `python3`, `awk` (đều là chuẩn).

## Luồng một lần audit

```bash
# 1. tạo instance
bash framework/scripts/new-instance.sh acme-prod "Acme production"

# 2. LAYER 1 — collection (mỗi domain một agent / script; read-only)
bash framework/scripts/checks/systemd_survey.sh
bash framework/scripts/checks/docker_survey.sh
bash framework/scripts/checks/k8s_survey.sh
bash framework/scripts/checks/observability_survey.sh   # stub
bash framework/scripts/checks/iac_cicd_survey.sh        # stub
#   → instances/acme-prod/logs/{checks.jsonl, raw/**}

# 3. kiểm tra + tổng hợp số liệu (deterministic)
bash framework/scripts/validate.sh instances/acme-prod/logs/checks.jsonl
python3 framework/scripts/rollup.py acme-prod           # → logs/coverage.md

# 4. LAYER 2 — synthesis: invoke agent `synthesizer`
#   → điền instances/acme-prod/inventory/01..07

# 5. LAYER 3 — insight: invoke agent `system-profiler`
#   → instances/acme-prod/reports/system-overview.md  + append findings/
```

Trong Claude Code cũng có slash command: `/audit-use`, `/audit-collect`,
`/audit-synthesize`, `/audit-profile`.

## Cấu trúc

```
framework/
  CLAUDE.md          vận hành
  CONTRACTS.md       producer/consumer + version — ĐỌC TRƯỚC
  VERSION CHANGELOG.md
  agents/            layer1-collection/ layer2-synthesis/ layer3-insight/
  schemas/           check-entry.schema.json + *.contract.md + versions.env
  scripts/           checks/ + new-instance.sh use-instance.sh validate.sh rollup.py
  templates/instance/  skeleton mà new-instance.sh copy
instances/
  <tên>/             inventory/ findings/ logs/ reports/ .audit-meta.yml
```

## Ghi chú

- Nếu Claude Code không nhận agent trong thư mục con của `.claude/agents/`: thay symlink
  thư mục bằng symlink từng file (`for f in framework/agents/**/*.md; do ln -s ...`).
- `.audit-current` (ở repo root) giữ tên instance đang active; `use-instance.sh` cập nhật nó.
# devops-audit-agent
