#!/usr/bin/env bash
# validate.sh <checks.jsonl>
# Kiểm mỗi dòng của checks.jsonl với schemas/check-entry.schema.json.
# Ưu tiên python3 + jsonschema; fallback kiểm cấu trúc bằng jq.
# Exit 0 nếu mọi dòng hợp lệ, 1 nếu có dòng hỏng, 2 nếu lỗi dùng.

set -uo pipefail

FRAMEWORK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCHEMA="${FRAMEWORK_ROOT}/schemas/check-entry.schema.json"
# shellcheck disable=SC1091
. "${FRAMEWORK_ROOT}/schemas/versions.env"

file="${1:-}"
if [ -z "$file" ] || [ ! -f "$file" ]; then
  echo "dùng: bash framework/scripts/validate.sh <đường-dẫn/checks.jsonl>" >&2
  exit 2
fi

n_total=$(grep -cve '^[[:space:]]*$' "$file" || true)
if [ "${n_total:-0}" -eq 0 ]; then
  echo "chú ý: $file rỗng (0 dòng) — chưa có check nào."
  exit 0
fi

# --- đường python3 + jsonschema ------------------------------------------------
if python3 -c 'import jsonschema' 2>/dev/null; then
  python3 - "$SCHEMA" "$file" "$SCHEMA_CHECK_ENTRY" <<'PY'
import json, sys
import jsonschema
schema_path, data_path, expected_ver = sys.argv[1], sys.argv[2], sys.argv[3]
schema = json.load(open(schema_path))
validator = jsonschema.Draft202012Validator(schema)
ok = bad = warn = 0
for i, line in enumerate(open(data_path), 1):
    line = line.strip()
    if not line:
        continue
    try:
        obj = json.loads(line)
    except json.JSONDecodeError as e:
        print(f"  dòng {i}: JSON hỏng — {e}")
        bad += 1
        continue
    errs = sorted(validator.iter_errors(obj), key=lambda e: e.path)
    if errs:
        bad += 1
        for e in errs:
            loc = "/".join(map(str, e.path)) or "(root)"
            print(f"  dòng {i}: {loc}: {e.message}")
    else:
        ok += 1
        sv = obj.get("schema_version", "")
        if sv.split(".")[0] != expected_ver.split(".")[0]:
            warn += 1
            print(f"  dòng {i}: CẢNH BÁO schema_version={sv} khác major so với {expected_ver}")
print(f"\n{ok} OK / {bad} hỏng / {warn} cảnh báo  (validator: jsonschema)")
sys.exit(1 if bad else 0)
PY
  exit $?
fi

# --- fallback: kiểm cấu trúc bằng jq -----------------------------------------
command -v jq >/dev/null 2>&1 || { echo "cần python3+jsonschema hoặc jq" >&2; exit 2; }
echo "(jsonschema không có — dùng kiểm cấu trúc bằng jq)"

req='["schema_version","instance","ts","run_id","host","domain","check","status","cmd","raw","summary"]'
domains='["systemd","docker","k8s","net","observability","iac"]'
statuses='["ok","denied","error","skipped","partial"]'

ok=0; bad=0; warn=0; ln=0
while IFS= read -r line; do
  ln=$((ln+1))
  [ -z "${line// }" ] && continue
  if ! printf '%s' "$line" | jq -e . >/dev/null 2>&1; then
    echo "  dòng ${ln}: JSON hỏng"; bad=$((bad+1)); continue
  fi
  errs=$(printf '%s' "$line" | jq -r --argjson req "$req" --argjson d "$domains" --argjson s "$statuses" '
    [ ( $req - (keys) | if length>0 then "thiếu key: \(.)" else empty end ),
      ( if (.domain as $x | $d | index($x)) == null then "domain lạ: \(.domain)" else empty end ),
      ( if (.status as $x | $s | index($x)) == null then "status lạ: \(.status)" else empty end ),
      ( if (.raw | test("^logs/raw/[a-z0-9]+/.+\\.txt$")) then empty else "raw sai định dạng: \(.raw)" end )
    ] | .[]' 2>/dev/null)
  if [ -n "$errs" ]; then
    bad=$((bad+1)); while IFS= read -r e; do echo "  dòng ${ln}: ${e}"; done <<< "$errs"
  else
    ok=$((ok+1))
    sv=$(printf '%s' "$line" | jq -r '.schema_version')
    [ "${sv%%.*}" = "${SCHEMA_CHECK_ENTRY%%.*}" ] || { warn=$((warn+1)); echo "  dòng ${ln}: CẢNH BÁO schema_version=${sv} khác major"; }
  fi
done < "$file"

echo
echo "${ok} OK / ${bad} hỏng / ${warn} cảnh báo  (validator: jq structural)"
[ "$bad" -eq 0 ]
