# 01 — Compute: systemd

> **Purpose:** Các dịch vụ chạy trực tiếp trên host qua systemd (không container hoá):
> tên unit, trạng thái, cổng nghe, timer, phụ thuộc khởi động.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** `bash scripts/checks/systemd_survey.sh` → `logs/raw/systemd/`.
> Một số check (`ss -tlnp` để thấy PID) cần root.

## Hosts đã khảo sát

| Host | OS / kernel | systemd version | run_id |
|---|---|---|---|
| _?_ | | | |

## Services (enabled / active)

| Unit | Active | Enabled | Cổng nghe | Mô tả / vai trò | Nguồn |
|---|---|---|---|---|---|
| _?_ | | | | | |

## Failed units

| Unit | Lỗi | Từ khi nào | Nguồn |
|---|---|---|---|
| _(chưa có dữ liệu)_ | | | |

## Timers / cron

| Timer/cron | Lịch | Chạy gì | Nguồn |
|---|---|---|---|
| _?_ | | | |

## Cổng đang nghe (host)

| Proto | Địa chỉ:cổng | Process | Public? | Nguồn |
|---|---|---|---|---|
| _?_ | | | | |

## Open questions

- [ ] Dịch vụ nào là "chính" (business-critical) trên host này?
- [ ] Có unit nào `enabled` nhưng `inactive` (định chạy mà không chạy)?
- [ ] Journald có giới hạn dung lượng / có forward đi đâu không? → liên kết `04-observability.md`
- [ ] Có dịch vụ nghe `0.0.0.0` mà lẽ ra chỉ nên `127.0.0.1`? → cân nhắc ghi `risks.md`

## Links

- Phụ thuộc sang service khác: [07-dependencies-map.md](07-dependencies-map.md)
- Firewall / exposure: [05-networking.md](05-networking.md)
