#!/usr/bin/env bash
# new-instance.sh <name> [system_description]
# Tạo instances/<name>/ từ framework/templates/instance/, điền .audit-meta.yml,
# và set instance đó thành active (.audit-current).

set -euo pipefail

FRAMEWORK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "${FRAMEWORK_ROOT}/.." && pwd)"

name="${1:-}"
desc="${2:-}"

if [ -z "$name" ]; then
  echo "dùng: bash framework/scripts/new-instance.sh <name> [\"mô tả hệ thống\"]" >&2
  exit 2
fi
if ! printf '%s' "$name" | grep -qE '^[a-z0-9][a-z0-9-]*$'; then
  echo "tên không hợp lệ: '$name' — chỉ [a-z0-9-], bắt đầu bằng chữ/số (kebab-case)" >&2
  exit 2
fi

dest="${REPO_ROOT}/instances/${name}"
if [ -e "$dest" ]; then
  echo "đã tồn tại: instances/${name} — chọn tên khác hoặc xoá thủ công" >&2
  exit 1
fi

# shellcheck disable=SC1091
. "${FRAMEWORK_ROOT}/schemas/versions.env"
fw_version="$(head -n1 "${FRAMEWORK_ROOT}/VERSION" | tr -d '[:space:]')"
today="$(date -u +%Y-%m-%d)"
[ -n "$desc" ] || desc="$name"

mkdir -p "${REPO_ROOT}/instances"
cp -r "${FRAMEWORK_ROOT}/templates/instance" "$dest"
# đảm bảo file nền tồn tại (một số hệ cp bỏ qua file rỗng / .gitkeep)
mkdir -p "${dest}/logs/raw"
: > "${dest}/logs/checks.jsonl"
touch "${dest}/logs/raw/.gitkeep"

cat > "${dest}/.audit-meta.yml" <<EOF
instance: ${name}
system_name: "${desc//\"/\'}"
created: ${today}
framework_version: ${fw_version}
schema_versions:
  check-entry: ${SCHEMA_CHECK_ENTRY}
  inventory-doc: ${SCHEMA_INVENTORY_DOC}
  report: ${SCHEMA_REPORT}
EOF

printf '%s\n' "$name" > "${REPO_ROOT}/.audit-current"

cat >&2 <<EOF
✓ tạo instances/${name}/  (framework ${fw_version}, active)

bước tiếp:
  bash framework/scripts/checks/systemd_survey.sh
  bash framework/scripts/checks/docker_survey.sh
  bash framework/scripts/checks/k8s_survey.sh
  bash framework/scripts/validate.sh instances/${name}/logs/checks.jsonl
  python3 framework/scripts/rollup.py ${name}
EOF
