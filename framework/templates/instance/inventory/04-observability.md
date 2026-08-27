# 04 — Observability

> **Purpose:** Cách hệ thống được quan sát: metrics, logs, traces, alerting, dashboards,
> uptime/synthetic. Ai thu, lưu ở đâu, giữ bao lâu, ai nhận cảnh báo.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** suy ra từ systemd/docker/k8s survey (tên process/container/pod:
> prometheus, grafana, loki, alertmanager, node-exporter, otel-collector, fluent-bit,
> vector, telegraf, datadog-agent, …) + đọc config nếu tiếp cận được (read-only).

## Metrics

| Thành phần | Chạy ở đâu | Scrape/nguồn | Lưu trữ / retention | Nguồn |
|---|---|---|---|---|
| _?_ | | | | |

## Logs

| Thành phần | Thu từ đâu | Đích (backend) | Retention | Nguồn |
|---|---|---|---|---|
| _? (journald, fluent-bit, …)_ | | | | |

## Traces

| Thành phần | Instrumentation | Backend | Sampling | Nguồn |
|---|---|---|---|---|
| _?_ | | | | |

## Alerting & on-call

| Kênh cảnh báo | Nguồn rule | Đích (Slack/PagerDuty/email) | Nguồn |
|---|---|---|---|
| _?_ | | | |

## Dashboards / uptime

| Công cụ | URL / vị trí | Ghi chú | Nguồn |
|---|---|---|---|
| _?_ | | | |

## Open questions

- [ ] Có "blind spot" nào không: dịch vụ nào không có metrics/log gửi đi đâu cả?
- [ ] Alert có thực sự tới người không (test gần nhất)? → có thể là `risks.md`
- [ ] Retention log/metric đủ cho điều tra sự cố (ví dụ ≥ 14 ngày)?
- [ ] Dữ liệu quan sát có chứa PII/secret bị log nhầm không?

## Links

- Nguồn tín hiệu: [01-compute-systemd.md](01-compute-systemd.md), [02-compute-docker.md](02-compute-docker.md), [03-compute-k8s.md](03-compute-k8s.md)
