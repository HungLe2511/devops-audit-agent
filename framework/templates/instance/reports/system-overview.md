# System Overview — _(chưa tạo)_

> **Instance:** _?_   **Framework:** _?_   **Generated:** _?_
> **Run_ids đã dùng:** _—_
> **Độ phủ:** _0/6 domain, 0 host_ — chi tiết §6

_File này do layer 3 `system-profiler` tạo. Cấu trúc bắt buộc: `framework/schemas/report.contract.md`._

## 1. Tóm tắt điều hành

_(3–6 câu, ngôn ngữ thường, cho người chưa biết gì về hệ thống)_

## 2. Hệ thống triển khai

| Hệ thống | Vai trò | Chạy ở đâu | Phụ thuộc chính | Health | Bằng chứng |
|---|---|---|---|---|---|
| _?_ | | | | | |

## 3. Đường đi lưu lượng

```mermaid
graph LR
  client([client]) --> edge[?]
  edge --> app[?]
  app --> data[(?)]
```

_(prose giải thích; nét đứt cho phần giả thuyết + gap G-xxx)_

## 4. Vấn đề & rủi ro

_(xếp hạng theo severity; mỗi mục → findings/risks.md#R-xxx; không bằng chứng thì xuống §5)_

## 5. Điểm mù

_(cái chưa quan sát được + nghi ngờ chưa đủ bằng chứng; mỗi mục → findings/gaps.md#G-xxx)_

## 6. Độ phủ khảo sát

_(chép/tóm từ logs/coverage.md — bảng domain × trạng thái, host, lần khảo sát gần nhất; nêu rõ domain chưa khảo sát)_
