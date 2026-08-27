#!/usr/bin/env bash
# _lib.sh — helpers dùng chung cho các script khảo sát (layer 1).
# Thiết kế: read-only, không side-effect, ghi log append-only.
#
# TÁCH BIỆT:
#   FRAMEWORK_ROOT — nơi script/schema ở (suy từ vị trí file này)
#   AUDIT_ROOT     — nơi GHI output, = thư mục instance đang audit
#
# API:
#   run_check <domain> <check-slug> <command...>
#       Chạy command (chỉ khi tool tồn tại), gom stdout+stderr vào
#       $AUDIT_ROOT/logs/raw/<domain>/<check-slug>.txt, phân loại status,
#       append 1 dòng JSON vào $AUDIT_ROOT/logs/checks.jsonl.
#   log_check <domain> <check> <status> <cmd> <raw_path> <summary>
#       Ghi log thủ công (khi bạn tự chạy lệnh phức tạp).
#
# Phân giải AUDIT_ROOT (dừng ở lần đầu thành công):
#   1. $AUDIT_ROOT nếu đã set
#   2. <repo>/instances/$(cat <repo>/.audit-current)
#   3. đi ngược từ $PWD tìm thư mục chứa .audit-meta.yml
#   4. thất bại -> exit 1 kèm hướng dẫn

set -uo pipefail

FRAMEWORK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"   # .../framework
REPO_ROOT="$(cd "${FRAMEWORK_ROOT}/.." && pwd)"

_resolve_audit_root() {
  if [ -n "${AUDIT_ROOT:-}" ]; then
    printf '%s' "$AUDIT_ROOT"; return 0
  fi
  if [ -f "${REPO_ROOT}/.audit-current" ]; then
    local name; name="$(head -n1 "${REPO_ROOT}/.audit-current" | tr -d '[:space:]')"
    if [ -n "$name" ] && [ -d "${REPO_ROOT}/instances/${name}" ]; then
      printf '%s' "${REPO_ROOT}/instances/${name}"; return 0
    fi
  fi
  local d="$PWD"
  while [ "$d" != "/" ]; do
    [ -f "${d}/.audit-meta.yml" ] && { printf '%s' "$d"; return 0; }
    d="$(dirname "$d")"
  done
  return 1
}

if ! AUDIT_ROOT="$(_resolve_audit_root)"; then
  cat >&2 <<EOF
FATAL: không xác định được instance đang audit.
  → chạy:  bash ${FRAMEWORK_ROOT}/scripts/use-instance.sh <tên-instance>
  → hoặc:  AUDIT_ROOT=/đường/dẫn/instances/<tên> bash <script>
  → hoặc:  cd vào trong instances/<tên>/ rồi chạy lại
EOF
  exit 1
fi

LOG_JSONL="${AUDIT_ROOT}/logs/checks.jsonl"
RAW_DIR="${AUDIT_ROOT}/logs/raw"
HOST_FQDN="$(hostname -f 2>/dev/null || hostname 2>/dev/null || echo unknown)"
RUN_ID="$(date -u +%Y%m%dT%H%M%SZ)-$$"

# --- metadata instance (đọc từ .audit-meta.yml, fallback từ versions.env) -------
# Parser tối giản: lấy value của 1 key theo tên (không quan tâm nesting — các key
# ta cần đều là duy nhất trong file). Bỏ comment, khoảng trắng, và dấu nháy.
_meta_get() {  # _meta_get <key>
  local key=$1 meta="${AUDIT_ROOT}/.audit-meta.yml"
  [ -f "$meta" ] || return 1
  sed -n "s/^[[:space:]]*${key}:[[:space:]]*//p" "$meta" \
    | head -n1 | sed -e 's/[[:space:]]*#.*$//' -e 's/^["'\'']//' -e 's/["'\'']$//' -e 's/[[:space:]]*$//'
}

INSTANCE="$(_meta_get instance || true)"
[ -n "$INSTANCE" ] || INSTANCE="$(basename "$AUDIT_ROOT")"
SCHEMA_VERSION="$(_meta_get check-entry || true)"
if [ -z "$SCHEMA_VERSION" ] && [ -f "${FRAMEWORK_ROOT}/schemas/versions.env" ]; then
  # shellcheck disable=SC1091
  SCHEMA_VERSION="$(. "${FRAMEWORK_ROOT}/schemas/versions.env"; printf '%s' "${SCHEMA_CHECK_ENTRY:-}")"
fi
[ -n "$SCHEMA_VERSION" ] || SCHEMA_VERSION="1.0.0"

mkdir -p "${RAW_DIR}"
: >> "${LOG_JSONL}" || { echo "FATAL: không ghi được ${LOG_JSONL}" >&2; exit 1; }

# --- escape 1 chuỗi ngắn để nhúng vào JSON --------------------------------------
_esc() {
  local s=${1-}
  s=${s//\\/\\\\}
  s=${s//\"/\\\"}
  s=${s//$'\t'/\\t}
  s=${s//$'\r'/}
  s=${s//$'\n'/\\n}
  printf '%s' "$s"
}

# --- ghi 1 bản ghi log --------------------------------------------------------
log_check() {
  # log_check <domain> <check> <status> <cmd> <raw_path> <summary>
  local domain=$1 check=$2 status=$3 cmd=$4 raw=$5 summary=$6
  local ts rel
  ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  rel=${raw#"${AUDIT_ROOT}/"}
  printf '{"schema_version":"%s","instance":"%s","ts":"%s","run_id":"%s","host":"%s","domain":"%s","check":"%s","status":"%s","cmd":"%s","raw":"%s","summary":"%s"}\n' \
    "$SCHEMA_VERSION" "$(_esc "$INSTANCE")" "$ts" "$RUN_ID" "$(_esc "$HOST_FQDN")" \
    "$domain" "$check" "$status" "$(_esc "$cmd")" "$(_esc "$rel")" "$(_esc "$summary")" \
    >> "${LOG_JSONL}"
  printf '  [%-7s] %s/%s — %s\n' "$status" "$domain" "$check" "$summary" >&2
}

# --- chạy 1 check read-only -------------------------------------------------
run_check() {
  # run_check <domain> <check-slug> <command...>
  local domain=$1 check=$2
  shift 2
  local raw="${RAW_DIR}/${domain}/${check}.txt"
  local cmd="$*"
  mkdir -p "$(dirname "$raw")"

  if ! command -v "$1" >/dev/null 2>&1; then
    printf '(skipped: tool "%s" không có trên %s)\n' "$1" "$HOST_FQDN" > "$raw"
    log_check "$domain" "$check" "skipped" "$cmd" "$raw" "tool '$1' không khả dụng"
    return 0
  fi

  {
    printf '### cmd: %s\n### host: %s\n### ts: %s\n\n' \
      "$cmd" "$HOST_FQDN" "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  } > "$raw"

  local rc=0
  "$@" >> "$raw" 2>&1 || rc=$?

  local lines denied status summary
  local denied_re='permission denied|not permitted|forbidden|must be root|are you root|EACCES|Unauthorized|cannot list resource'
  lines=$(($(wc -l < "$raw") - 4)); [ "$lines" -lt 0 ] && lines=0
  denied=$(grep -icE "$denied_re" "$raw")
  if [ "$rc" -eq 0 ]; then
    status="ok"; summary="${lines} dòng output"
  elif [ "$rc" -eq 1 ] && [[ "$1" =~ ^(grep|egrep|fgrep|rg|ag)$ ]] && [ "$denied" -eq 0 ]; then
    # công cụ tìm kiếm: exit 1 = "không khớp mẫu nào". Với check kiểu "săn cấu hình xấu"
    # thì đây là kết quả TỐT, không phải lỗi.
    status="ok"; summary="không khớp mẫu nào (không có phát hiện)"
  elif [ "$rc" -eq 1 ] && grep -qiE 'no crontab for|no matching entries|nothing to list|^No resources found' "$raw"; then
    # "rỗng" hợp lệ, không phải lỗi
    status="ok"; summary="rỗng (không có mục nào)"
  elif [ "$denied" -gt 0 ] && [ "$lines" -gt "$denied" ]; then
    status="partial"; summary="một phần bị chặn quyền (exit ${rc}), vẫn có dữ liệu"
  elif [ "$denied" -gt 0 ]; then
    status="denied"; summary="thiếu quyền (exit ${rc})"
  else
    status="error"; summary="exit ${rc}, ${lines} dòng"
  fi
  log_check "$domain" "$check" "$status" "$cmd" "$raw" "$summary"
  return 0
}

banner() {
  printf '\n==== %s  (instance=%s, run_id=%s, host=%s) ====\n' \
    "$1" "$INSTANCE" "$RUN_ID" "$HOST_FQDN" >&2
}
