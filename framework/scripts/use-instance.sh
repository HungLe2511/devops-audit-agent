#!/usr/bin/env bash
# use-instance.sh <name>
# Đặt instance đang active (ghi .audit-current ở repo root). Không có tham số → in trạng thái.

set -euo pipefail

FRAMEWORK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "${FRAMEWORK_ROOT}/.." && pwd)"

name="${1:-}"

if [ -z "$name" ]; then
  cur="(chưa đặt)"
  [ -f "${REPO_ROOT}/.audit-current" ] && cur="$(head -n1 "${REPO_ROOT}/.audit-current")"
  echo "instance active: ${cur}"
  echo "instances hiện có:"
  if [ -d "${REPO_ROOT}/instances" ]; then
    find "${REPO_ROOT}/instances" -mindepth 1 -maxdepth 1 -type d -printf '  %f\n' | sort
  else
    echo "  (chưa có — dùng new-instance.sh)"
  fi
  exit 0
fi

if [ ! -d "${REPO_ROOT}/instances/${name}" ]; then
  echo "không có instances/${name} — tạo bằng: bash framework/scripts/new-instance.sh ${name}" >&2
  exit 1
fi

printf '%s\n' "$name" > "${REPO_ROOT}/.audit-current"
echo "✓ instance active: ${name}"
