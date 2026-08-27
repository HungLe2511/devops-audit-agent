# 02 — Compute: Docker

> **Purpose:** Container chạy bằng Docker/Compose trên host: image, cổng publish,
> mount, restart policy, network, volume.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** `bash scripts/checks/docker_survey.sh` → `logs/raw/docker/`.
> Cần quyền `docker.sock`. Script **không** lấy giá trị biến môi trường (chỉ tên biến).

## Docker daemon

| Host | Docker version | Storage driver | Logging driver | rootless? | Nguồn |
|---|---|---|---|---|---|
| _?_ | | | | | |

## Containers

| Name | Image (+digest) | State | Restart | Ports publish | Mounts | Network | Nguồn |
|---|---|---|---|---|---|---|---|
| _?_ | | | | | | | |

## Compose projects

| Project | File path | Services | Nguồn |
|---|---|---|---|
| _?_ | | | |

## Networks / Volumes

| Loại | Tên | Driver | Dùng bởi | Nguồn |
|---|---|---|---|---|
| network | _?_ | | | |
| volume | _?_ | | | |

## Open questions

- [ ] Container nào có `restart: no` mà lẽ ra cần `unless-stopped`?
- [ ] Có container nào `--privileged` hoặc mount `/var/run/docker.sock`? → `risks.md`
- [ ] Image dùng tag `latest` / không pin digest? → `risks.md`
- [ ] Volume nào chứa state quan trọng và có được backup không? → `07-dependencies-map.md`
- [ ] Log driver mặc định `json-file` không giới hạn size → nguy cơ đầy đĩa?

## Links

- Reverse proxy / ingress phía trước container: [05-networking.md](05-networking.md)
- Quan hệ container ↔ DB / service ngoài: [07-dependencies-map.md](07-dependencies-map.md)
