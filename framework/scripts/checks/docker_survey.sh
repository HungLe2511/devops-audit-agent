#!/usr/bin/env bash
# docker_survey.sh — khảo sát lớp compute chạy bằng Docker / Compose.
# Read-only. KHÔNG chạy container, KHÔNG pull image, KHÔNG sửa network/volume.
#
# Dùng: bash framework/scripts/checks/docker_survey.sh   (instance qua .audit-current / AUDIT_ROOT)
# Cần quyền truy cập docker.sock (thường là group `docker` hoặc root).

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

banner "docker survey"

# --- preflight: có nói chuyện được với docker daemon không? -------------------
DOCKER_OK=0
if command -v docker >/dev/null 2>&1; then
  mkdir -p "${RAW_DIR}/docker"
  if err=$(docker version --format '{{.Server.Version}}' 2>&1 >/dev/null); [ -z "$err" ]; then
    DOCKER_OK=1
  else
    printf '%s\n' "$err" > "${RAW_DIR}/docker/preflight.txt"
    log_check docker preflight denied "docker version" "${RAW_DIR}/docker/preflight.txt" \
      "không kết nối được docker daemon — bỏ qua các check cần daemon"
  fi
fi

# --- daemon ------------------------------------------------------------------
run_check docker client-version docker version --format '{{json .Client}}'
if [ "$DOCKER_OK" -eq 1 ]; then
  run_check docker version   docker version
  run_check docker info      docker info
  run_check docker disk-usage docker system df -v
fi

# /etc/docker/daemon.json: không tồn tại = "dùng cấu hình mặc định", không phải lỗi
if [ -r /etc/docker/daemon.json ]; then
  run_check docker daemon-json cat /etc/docker/daemon.json
else
  printf '/etc/docker/daemon.json không tồn tại — daemon dùng cấu hình mặc định\n' \
    > "${RAW_DIR}/docker/daemon-json.txt"
  log_check docker daemon-json ok "test -r /etc/docker/daemon.json" \
    "${RAW_DIR}/docker/daemon-json.txt" "không có daemon.json (mặc định)"
fi

# --- inventory đối tượng (cần daemon) ------------------------------------
if [ "$DOCKER_OK" -eq 1 ]; then
  run_check docker ps          docker ps -a --no-trunc --format '{{json .}}'
  run_check docker images      docker images --digests --format '{{json .}}'
  run_check docker networks    docker network ls --format '{{json .}}'
  run_check docker volumes     docker volume ls --format '{{json .}}'
  run_check docker compose-ls  docker compose ls --all --format json
fi

# --- chi tiết từng container -------------------------------------------------
if [ "$DOCKER_OK" -eq 1 ]; then
  cids=$(docker ps -aq 2>/dev/null || true)
  if [ -n "${cids}" ]; then
    # inspect gộp: ports, mounts, env keys (CHỈ tên biến, không lấy value),
    # restart policy, image, labels
    raw="${RAW_DIR}/docker/container-inspect.txt"
    mkdir -p "$(dirname "$raw")"
    {
      printf '### cmd: docker inspect <all containers> (lọc field; env chỉ giữ TÊN biến)\n\n'
      # shellcheck disable=SC2086
      docker inspect $cids --format \
        '=== {{.Name}} ===
image:    {{.Config.Image}}
state:    {{.State.Status}} (restart={{.HostConfig.RestartPolicy.Name}})
created:  {{.Created}}
ports:    {{json .NetworkSettings.Ports}}
mounts:   {{range .Mounts}}{{.Type}}:{{.Source}}->{{.Destination}}({{if .RW}}rw{{else}}ro{{end}}) {{end}}
networks: {{range $k,$v := .NetworkSettings.Networks}}{{$k}} {{end}}
env-keys: {{range .Config.Env}}{{. }}
          {{end}}
' 2>&1 | sed -E 's/^([[:space:]]*)([A-Za-z_][A-Za-z0-9_]*)=.*/\1\2=<redacted>/'
    } > "$raw"
    log_check docker container-inspect ok "docker inspect (filtered)" "$raw" \
      "$(printf '%s\n' "$cids" | wc -l | tr -d ' ') container"
  else
    printf 'docker ps -aq: không có container nào\n' > "${RAW_DIR}/docker/container-inspect.txt"
    log_check docker container-inspect ok "docker ps -aq" \
      "${RAW_DIR}/docker/container-inspect.txt" "0 container"
  fi
fi

# --- rò rỉ cấu hình phổ biến trong compose file ---------------------------
# Chỉ quét các thư mục triển khai; KHÔNG quét toàn bộ /home (dễ dính project lạ).
# Ghi đè bằng: COMPOSE_SCAN_DIRS="/opt /srv /path/to/deploy" bash ... docker_survey.sh
COMPOSE_SCAN_DIRS="${COMPOSE_SCAN_DIRS:-/opt /srv /root /etc/docker}"
# shellcheck disable=SC2086
run_check docker risky-compose \
  grep -rIn --include='*compose*.y*ml' -e 'privileged:[[:space:]]*true' -e '/var/run/docker.sock' -e 'network_mode:[[:space:]]*host' $COMPOSE_SCAN_DIRS

echo >&2
if [ "$DOCKER_OK" -eq 1 ]; then
  echo "Xong. layer2 synthesizer: đọc \$AUDIT_ROOT/logs/raw/docker/ → inventory/02-compute-docker.md" >&2
else
  echo "Docker daemon không truy cập được — xem findings/gaps.md. Cần 'sudo' hoặc thêm user vào group 'docker'." >&2
fi
