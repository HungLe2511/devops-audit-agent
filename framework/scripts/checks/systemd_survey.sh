#!/usr/bin/env bash
# systemd_survey.sh — khảo sát lớp compute chạy trực tiếp trên host (systemd).
# Read-only. Kết quả: logs/raw/systemd/*.txt + các dòng trong logs/checks.jsonl.
#
# Dùng: bash framework/scripts/checks/systemd_survey.sh   (instance qua .audit-current / AUDIT_ROOT)
# Một số check cần root để thấy PID/owner của socket — thiếu quyền sẽ ghi status=denied.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

banner "systemd survey"

# --- nền tảng OS ---------------------------------------------------------------
run_check systemd os-release       cat /etc/os-release
run_check systemd kernel           uname -a
run_check systemd uptime           uptime
run_check systemd cpu-mem          free -h
run_check systemd disk             df -hT
run_check systemd systemd-version  systemctl --version

# --- trạng thái services -----------------------------------------------------
run_check systemd default-target   systemctl get-default
run_check systemd list-units       systemctl list-units --type=service --all --no-pager --no-legend
run_check systemd list-unit-files  systemctl list-unit-files --type=service --no-pager --no-legend
run_check systemd enabled-services systemctl list-unit-files --type=service --state=enabled --no-pager --no-legend
run_check systemd failed-units     systemctl --failed --no-pager
run_check systemd timers           systemctl list-timers --all --no-pager

# --- tài nguyên & khởi động --------------------------------------------------
run_check systemd boot-blame       systemd-analyze blame
run_check systemd critical-chain   systemd-analyze critical-chain

# --- mạng nghe (listening sockets) ------------------------------------------
run_check systemd listening-tcp    ss -tlnp
run_check systemd listening-udp    ss -ulnp

# --- log ---------------------------------------------------------------------
run_check systemd journal-usage    journalctl --disk-usage
run_check systemd journal-errors   journalctl -p err -b --no-pager --lines=200

# --- cron truyền thống (nếu có) --------------------------------------------
run_check systemd crontab-root     crontab -l
run_check systemd cron.d           ls -la /etc/cron.d /etc/cron.daily /etc/cron.hourly

echo >&2
echo "Xong. layer2 synthesizer: đọc \$AUDIT_ROOT/logs/raw/systemd/ → inventory/01-compute-systemd.md" >&2
