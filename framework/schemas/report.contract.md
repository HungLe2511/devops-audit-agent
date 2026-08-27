# Contract: `reports/system-overview.md`  —  v1.0.0

**Producer:** layer3 `system-profiler`  ·  **Consumer:** người (engineer mới, quản lý, khách hàng).

Mục tiêu: một tài liệu đọc-được-trong-10-phút mô tả hệ thống + vấn đề, mọi khẳng định
truy được về bằng chứng.

## Front matter bắt buộc (blockquote đầu file)

```
> **Instance:** <tên>   **Framework:** <version>   **Generated:** YYYY-MM-DD
> **Run_ids đã dùng:** <danh sách run_id mà báo cáo này chưng cất từ đó>
> **Độ phủ:** <domain đã khảo sát>/<tổng>, <host> host — chi tiết §6
```

## 6 mục bắt buộc, đúng thứ tự

### 1. Tóm tắt điều hành
3–6 câu, ngôn ngữ thường, cho người chưa biết gì về hệ thống. Nó là gì, chạy trên nền
tảng nào, thành phần chính, tình trạng chung. Không jargon không giải thích.

### 2. Hệ thống triển khai
Bảng: `Hệ thống | Vai trò | Chạy ở đâu | Phụ thuộc chính | Health | Bằng chứng`.
Một hàng cho mỗi "hệ thống" có ý nghĩa nghiệp vụ (app service, datastore, hạ tầng hỗ trợ
như ingress / CI runner / stack quan sát). Cột Bằng chứng = `run_id` hoặc file inventory.

### 3. Đường đi lưu lượng
Sơ đồ ```mermaid``` (client → edge → app → data) + 1 đoạn prose giải thích. Nếu có chỗ
chưa rõ, vẽ nét đứt + ghi "(giả thuyết — gap G-xxx)".

### 4. Vấn đề & rủi ro
Danh sách **xếp hạng theo severity**. Mỗi mục:
`[Severity] Tiêu đề` — mô tả 1–2 câu — **Bằng chứng:** run_id — **→** `findings/risks.md#R-xxx`.
Mọi mục ở đây phải có mục tương ứng trong `findings/risks.md`. Không bằng chứng → KHÔNG
đưa vào đây, đưa xuống §5.

### 5. Điểm mù
Cái chưa quan sát được (thiếu quyền / thiếu access / ngoài phạm vi). Mỗi mục `→ findings/gaps.md#G-xxx`.
Gồm cả "nghi ngờ nhưng chưa đủ bằng chứng để gọi là rủi ro".

### 6. Độ phủ khảo sát
Chép/tóm từ `logs/coverage.md`: bảng domain × trạng thái, host đã chạm, lần khảo sát gần
nhất mỗi domain. Nêu rõ domain nào **chưa** khảo sát.

## Quy tắc bất biến

- Mọi câu ở §1–4 truy được về `inventory/*.md` → về `run_id`. Nếu phải suy luận, gắn nhãn
  **[suy luận]**; nếu là khuyến nghị, gắn **[khuyến nghị]**.
- Không đề xuất hành động thay đổi hệ thống ngoài §4 (và luôn ở dạng khuyến nghị, không phải mệnh lệnh).
- Báo cáo là snapshot: ghi rõ `Generated` + `Run_ids`. Chạy lại → file mới đè file cũ, nhưng
  `findings/` và `inventory/` giữ lịch sử.
