# 00 — Overview

> **Purpose:** Bức tranh tổng thể của hệ thống — ai chạy gì, ở đâu, mức tin cậy bao nhiêu.
> Đây là điểm vào; mỗi mục trỏ tới file inventory chi tiết.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** layer 2 `synthesizer` tổng hợp từ 01–07 + `logs/coverage.md`; đoạn prose
> "Tổng quan" do layer 3 `system-profiler` viết.

## System at a glance

| Hạng mục | Giá trị | Nguồn (run_id / file) | Độ tin cậy |
|---|---|---|---|
| Môi trường (prod/staging/…) | _?_ | | |
| Số host vật lý/VM | _?_ | | |
| Nền tảng điều phối chính | _? (systemd / docker / k8s)_ | | |
| Cloud / on-prem | _?_ | | |
| Điểm vào lưu lượng (ingress/LB) | _?_ | | |
| Kho IaC / CI-CD | _?_ | | |
| Stack quan sát (metrics/logs/traces) | _?_ | | |

## Bản đồ khu vực

| # | Khu vực | File | Trạng thái khảo sát |
|---|---|---|---|
| 01 | Compute — systemd | [01-compute-systemd.md](01-compute-systemd.md) | ⬜ chưa bắt đầu |
| 02 | Compute — Docker | [02-compute-docker.md](02-compute-docker.md) | ⬜ chưa bắt đầu |
| 03 | Compute — Kubernetes | [03-compute-k8s.md](03-compute-k8s.md) | ⬜ chưa bắt đầu |
| 04 | Observability | [04-observability.md](04-observability.md) | ⬜ chưa bắt đầu |
| 05 | Networking | [05-networking.md](05-networking.md) | ⬜ chưa bắt đầu |
| 06 | IaC & CI/CD | [06-iac-cicd.md](06-iac-cicd.md) | ⬜ chưa bắt đầu |
| 07 | Dependencies map | [07-dependencies-map.md](07-dependencies-map.md) | ⬜ chưa bắt đầu |

Ký hiệu: ⬜ chưa bắt đầu · 🟡 đang làm · 🟢 đủ dùng · 🔴 bị chặn (xem `findings/gaps.md`)

## Tóm tắt phát hiện

- **Gaps:** xem [findings/gaps.md](../findings/gaps.md) — _0 mục_
- **Risks:** xem [findings/risks.md](../findings/risks.md) — _0 mục_
- **Decisions:** xem [findings/decisions.md](../findings/decisions.md) — _0 mục_

## Open questions

- [ ] Phạm vi audit: chỉ 1 host hay toàn fleet?
- [ ] Có được phép chạy check cần `sudo` không?
- [ ] Có nhiều cluster / nhiều kube-context không?
