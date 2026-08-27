# 05 — Networking

> **Purpose:** Đường đi của lưu lượng từ ngoài vào trong: DNS → LB/ingress →
> reverse proxy → service. Firewall, cổng mở, TLS/cert, phân vùng mạng.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** `ss`/`ip`/`nft`/`iptables -S` (read-only) từ systemd survey; cấu hình
> nginx/traefik/haproxy/caddy nếu đọc được; `kubectl get ingress/svc`; DNS tra cứu công khai.

## Điểm vào (ingress path)

```
client → DNS(?) → LB(?) → reverse-proxy(?) → app(?)
```

| Bước | Thành phần | Địa chỉ / host | TLS | Nguồn |
|---|---|---|---|---|
| DNS | _?_ | | | |
| LB | _?_ | | | |
| Proxy | _?_ | | | |

## Cổng mở ra ngoài

| Host / node | Proto:cổng | Dịch vụ | Giới hạn nguồn (firewall/SG) | Nguồn |
|---|---|---|---|---|
| _?_ | | | | |

## Firewall / filtering

| Lớp | Công cụ | Chính sách mặc định | Nguồn |
|---|---|---|---|
| host | _? (nftables/iptables/ufw/firewalld)_ | | |
| cloud | _? (security group / NACL)_ | | |
| k8s | _? (NetworkPolicy / CNI)_ | | |

## TLS / chứng chỉ

| Domain | Cấp bởi | Hết hạn | Tự động gia hạn? | Nguồn |
|---|---|---|---|---|
| _?_ | | | | |

## Open questions

- [ ] Cổng nào đang mở ra Internet mà không cần thiết? → `risks.md`
- [ ] Có service nội bộ nào bị lộ do thiếu firewall / bind `0.0.0.0`? → `risks.md`
- [ ] Cert nào sắp hết hạn (< 30 ngày) và ai chịu trách nhiệm gia hạn?
- [ ] Traffic nội bộ giữa các service có mã hoá không (mTLS / VPC)?
- [ ] Egress: máy chủ được phép gọi ra đâu?

## Links

- Dịch vụ phía sau proxy: [01](01-compute-systemd.md) / [02](02-compute-docker.md) / [03](03-compute-k8s.md)
- Sơ đồ phụ thuộc: [07-dependencies-map.md](07-dependencies-map.md)
