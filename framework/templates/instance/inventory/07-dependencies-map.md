# 07 — Dependencies Map

> **Purpose:** Ai gọi ai. Gộp quan sát từ các file 01–06 thành một sơ đồ phụ thuộc:
> service → service, service → datastore, service → bên thứ ba, + đường dữ liệu quan trọng.
>
> **Last updated:** _(chưa khảo sát)_ — run_id: `—`
>
> **Method:** tổng hợp thủ công từ: cổng nghe + client config + biến môi trường (tên) +
> k8s Service/Endpoints + reverse-proxy upstream + DNS. Ghi rõ mỗi cạnh dựa trên bằng chứng nào.

## Sơ đồ (nháp)

```mermaid
graph LR
  client([client]) --> proxy[reverse proxy / ingress ?]
  proxy --> app[app service ?]
  app --> db[(datastore ?)]
  app --> ext[third-party API ?]
  app --> cache[(cache ?)]
```

_Cập nhật sơ đồ này khi có dữ liệu thật; giữ nó khớp với bảng bên dưới._

## Cạnh phụ thuộc

| Từ | Đến | Giao thức / cổng | Bắt buộc? | Bằng chứng (run_id / file) |
|---|---|---|---|---|
| _?_ | _?_ | | | |

## Datastores

| Store | Loại | Ai dùng | Backup? | Vị trí | Nguồn |
|---|---|---|---|---|---|
| _?_ | | | | | |

## Phụ thuộc bên ngoài (third-party)

| Dịch vụ | Dùng để làm gì | Điều gì hỏng nếu nó down | Nguồn |
|---|---|---|---|
| _?_ | | | |

## Single points of failure (giả thuyết)

| Thành phần | Vì sao là SPOF | Ảnh hưởng | → risk? |
|---|---|---|---|
| _?_ | | | |

## Open questions

- [ ] Có phụ thuộc vòng (circular) giữa các service không?
- [ ] Thành phần nào không có phương án dự phòng?
- [ ] Đường dữ liệu nào đi qua bên thứ ba mà chưa được ghi nhận?

## Links

- [01](01-compute-systemd.md) · [02](02-compute-docker.md) · [03](03-compute-k8s.md) · [05](05-networking.md)
- Rủi ro liên quan: [../findings/risks.md](../findings/risks.md)
