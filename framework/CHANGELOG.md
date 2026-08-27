# CHANGELOG — devops-audit framework

Ghi mọi thay đổi ảnh hưởng tới **contract** giữa các lớp. Version framework (`VERSION`)
và version từng schema (`schemas/versions.env`) đi theo semver.

Quy tắc bump (áp cho từng schema):
- **patch** — làm rõ mô tả, không đổi hình dạng dữ liệu. Consumer cũ vẫn chạy.
- **minor** — thêm field **optional**, thêm giá trị enum. Consumer cũ vẫn chạy, chỉ bỏ qua field mới.
- **major** — bỏ/đổi tên field, đổi kiểu, thêm field **required**. Consumer PHẢI cập nhật.
  Kèm ghi chú migration ở đây.

---

## framework 1.0.0 — 2026-08-27

Phiên bản đầu. Tách `devops-audit` scaffold thành `framework/` + `instances/`.

| Schema | Version | Ghi chú |
|---|---|---|
| `check-entry` | 1.0.0 | 11 field, thêm `schema_version` + `instance` so với scaffold gốc |
| `inventory-doc` | 1.0.0 | cố định hoá khung Purpose/Last updated/Method/Observations/Open questions/Links |
| `report` | 1.0.0 | 6 mục cho `reports/system-overview.md` |

Migration từ scaffold gốc (không có version): dữ liệu `logs/` cũ không tương thích
(thiếu `schema_version`, `instance`); tạo instance mới và khảo sát lại.
