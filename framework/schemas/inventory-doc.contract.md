# Contract: `inventory/*.md`  —  v1.0.0

**Producer:** layer2 `synthesizer`  ·  **Consumer:** layer3 `system-profiler`, người đọc.

Layer2 KHÔNG được sáng tạo cấu trúc mới. Mỗi file trong `inventory/` phải giữ đúng khung
dưới đây (khung do `framework/templates/instance/inventory/` cung cấp sẵn).

## Khung bắt buộc cho mọi file `NN-*.md`

1. **Tiêu đề** `# NN — <Tên khu vực>`
2. **Block dẫn nhập** (blockquote) gồm đúng 3 nhãn:
   - `**Purpose:**` — 1–2 câu
   - `**Last updated:**` — `YYYY-MM-DD` + `run_id: <id>` gần nhất đã dùng để cập nhật file
     (hoặc `_(chưa khảo sát)_ — run_id: —` nếu chưa)
   - `**Method:**` — script/lệnh đã dùng để lấy dữ liệu
3. **≥1 bảng Observations** — mỗi bảng PHẢI có cột cuối tên `Nguồn`.
4. **Mục `## Open questions`** — checklist `- [ ]`.
5. **Mục `## Links`** — liên kết chéo tới file inventory / findings khác.

## Quy tắc điền (bất biến)

- **Không `Nguồn` → không viết.** Mỗi ô dữ liệu trong bảng Observations phải truy được về
  một `run_id` (trong `logs/checks.jsonl`) hoặc một đường `logs/raw/<domain>/<check>.txt`.
  Ô `Nguồn` chứa giá trị đó.
- **Không quan sát được → không đoán.** Chuyển thành 1 mục trong `findings/gaps.md`
  (kèm `Blocker` + `Next step`), rồi để ô giá trị là `_?_` và ghi `→ gaps G-xxx` ở `Nguồn`.
- **Phân biệt quan sát vs suy luận.** Bảng Observations chỉ chứa quan sát trực tiếp.
  Suy luận (vd "service này có vẻ là entrypoint") để ở mục `## Open questions` hoặc chuyển
  cho layer3.
- **Append, đừng ghi đè lịch sử.** Khi khảo sát lại: thêm dòng mới nếu giá trị đổi, cập nhật
  `Last updated`. Không xoá quan sát cũ có `run_id` — đánh dấu `(cũ, run_id X)` nếu cần.
- **Cross-check:** cập nhật bảng trạng thái ở `00-overview.md` và sơ đồ ở `07-dependencies-map.md`
  khi phát hiện liên kết mới.

## Sub-structure thêm cho 2 file đặc biệt

### `00-overview.md`
- Bảng **System at a glance** (Hạng mục | Giá trị | Nguồn | Độ tin cậy) — giữ nguyên các hàng.
- Bảng **Bản đồ khu vực** — cập nhật cột "Trạng thái khảo sát" (⬜ 🟡 🟢 🔴).
- Mục **Tóm tắt phát hiện** — đếm số mục gaps/risks/decisions.
- (layer3 bổ sung) đoạn văn **Tổng quan** — prose, mọi câu truy về `run_id`.

### `07-dependencies-map.md`
- Một sơ đồ ```mermaid``` `graph LR` — phải khớp với bảng cạnh bên dưới.
- Bảng **Cạnh phụ thuộc** (Từ | Đến | Giao thức/cổng | Bắt buộc? | Bằng chứng).
- Bảng **Datastores**, **Phụ thuộc bên ngoài**, **SPOF (giả thuyết)**.
