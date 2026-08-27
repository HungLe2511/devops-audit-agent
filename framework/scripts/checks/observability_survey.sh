#!/usr/bin/env bash
# observability_survey.sh — STUB. Khảo sát stack quan sát (metrics/logs/traces/alerting).
# Read-only. Phần lớn "quan sát" ở đây là SUY LUẬN từ tiến trình/container/pod đang chạy
# + đọc config nếu tiếp cận được — nên agent observability-surveyor sẽ làm nhiều việc thủ công.
#
# Dùng: bash framework/scripts/checks/observability_survey.sh
#
# TODO(mở rộng): thêm check khi biết stack cụ thể. Danh sách gợi ý ở cuối file.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

banner "observability survey (stub)"

# --- dấu hiệu tiến trình phổ biến trên host ---------------------------------
run_check observability processes \
  bash -c "ps -eo comm,args | grep -iE 'prometheus|grafana|alertmanager|loki|tempo|jaeger|otel|opentelemetry|fluent-?bit|fluentd|vector|telegraf|node_exporter|cadvisor|datadog|newrelic|victoria' | grep -v grep || true"

# --- cổng nghe điển hình của observability (đối chiếu với systemd/listening-*) -
run_check observability listening \
  bash -c "ss -tlnp 2>/dev/null | grep -E ':(9090|9093|9094|3000|3100|9100|8888|8889|4317|4318|16686|8125|8126|2003|8428)\\b' || true"

# --- config nếu đọc được (KHÔNG lấy secret/token bên trong) -----------------
run_check observability config-files \
  bash -c "ls -la /etc/prometheus /etc/grafana /etc/loki /etc/alertmanager /etc/otelcol* /etc/vector /etc/fluent-bit /etc/telegraf 2>/dev/null || true"

# --- journald: có forward đi đâu không? ------------------------------------
run_check observability journald-forward \
  bash -c "grep -sE '^(ForwardToSyslog|MaxRetentionSec|Storage|SystemMaxUse)' /etc/systemd/journald.conf /etc/systemd/journald.conf.d/*.conf 2>/dev/null || true"

cat >&2 <<'EOF'

STUB — mở rộng khi biết stack. Gợi ý check bổ sung:
  * prometheus: promtool check config; targets qua http://localhost:9090/api/v1/targets (read-only)
  * grafana:    liệt kê dashboard/datasource qua API (cần token — HỎI người dùng)
  * k8s:        kubectl get servicemonitor,podmonitor,prometheusrule -A  (nếu Prometheus Operator)
  * loki/vector: đọc pipeline config, xác định nguồn & đích log
  * alerting:   route cuối cùng (Slack/PagerDuty/email) — từ alertmanager.yml (che receiver secret)
layer2 synthesizer: đọc $AUDIT_ROOT/logs/raw/observability/ → inventory/04-observability.md
EOF
