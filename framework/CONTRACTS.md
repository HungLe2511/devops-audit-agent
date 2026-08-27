# CONTRACTS.md — xương sống của framework

> **Đọc file này TRƯỚC khi làm bất cứ việc gì.** Ba lớp agent không dùng chung code —
> chúng chỉ giao tiếp qua các *artifact có version* liệt kê dưới đây.

## 1. Sơ đồ 3 lớp

```
                   instances/<name>/
layer 1            ┌───────────────────────────────┐
collection  ─────► │ logs/checks.jsonl             │
(5 surveyor)       │ logs/raw/<domain>/<check>.txt │
                   └──────────────┬────────────────┘
                                  │
layer 2                           ▼
synthesis   ─────►  inventory/00-overview.md … 07-dependencies-map.md
(synthesizer)                     │
                                  ▼
layer 3            ┌───────────────────────────────┐
insight     ─────► │ reports/system-overview.md    │
(system-profiler)  │ + append findings/{risks,gaps} │
                   └───────────────────────────────┘

deterministic:  rollup.py :  logs/checks.jsonl ─► logs/coverage.md   (đầu vào cho layer 3)
                validate.sh:  logs/checks.jsonl ─► pass/fail vs check-entry.schema.json
```

## 2. Bảng producer / consumer

| Artifact | Producer | Consumer | Contract | Version |
|---|---|---|---|---|
| `logs/checks.jsonl` (mỗi dòng) | layer1 surveyor (qua `_lib.sh`) | layer2, layer3, `rollup.py`, `validate.sh` | [`schemas/check-entry.schema.json`](schemas/check-entry.schema.json) | 1.0.0 |
| `logs/raw/<domain>/<check>.txt` | layer1 surveyor | layer2 | header 4 dòng (`### cmd/host/ts`) + output thô | 1.0.0 |
| `logs/coverage.md` | `scripts/rollup.py` | layer3 | file generated, các mục cố định (xem đầu file) | 1.0.0 |
| `inventory/*.md` | layer2 `synthesizer` | layer3, người | [`schemas/inventory-doc.contract.md`](schemas/inventory-doc.contract.md) | 1.0.0 |
| `findings/gaps.md` | layer2 + layer3 + người | người, layer3 | cấu trúc mềm — `CLAUDE.md` §5 | 1.0.0 |
| `findings/risks.md` | layer2 + layer3 + người | người | cấu trúc mềm — `CLAUDE.md` §5 | 1.0.0 |
| `findings/decisions.md` | người (chủ yếu) | người | ADR — `CLAUDE.md` §5 | 1.0.0 |
| `reports/system-overview.md` | layer3 `system-profiler` | người | [`schemas/report.contract.md`](schemas/report.contract.md) | 1.0.0 |
| `.audit-meta.yml` | `scripts/new-instance.sh` | `_lib.sh`, mọi agent | §4 dưới đây | 1.0.0 |

## 3. Quy tắc phân lớp (bất biến)

1. **Chỉ đọc xuôi.** Lớp N chỉ đọc artifact do lớp `< N` sản xuất, cộng với các file
   contract trong `schemas/`. Không lớp nào đọc output của lớp cao hơn.
2. **Không đọc prompt của agent khác.** Agent chỉ đọc contract, không đọc file
   `agents/**/*.md` khác. Điều phối là việc của người / slash command.
3. **Artifact là biên giới.** Nếu layer2 cần dữ liệu layer1 không ghi ra → đó là thiếu
   sót của check, sửa `scripts/checks/`, không "luồn" qua đường khác.
4. **Mọi khẳng định có nguồn.** Không có `run_id`/đường raw hậu thuẫn → xuống `findings/gaps.md`,
   không viết vào inventory/report.
5. **Append-only cho `logs/`.** Không sửa/xoá `checks.jsonl` và `raw/`. Khảo sát lại = `run_id` mới.

## 4. `.audit-meta.yml` (mỗi instance có đúng 1 file)

```yaml
instance: <kebab-case, = tên thư mục instances/<name>>
system_name: "<mô tả người đọc được>"
created: <YYYY-MM-DD>
framework_version: <khớp framework/VERSION lúc tạo>
schema_versions:
  check-entry: <khớp SCHEMA_CHECK_ENTRY>
  inventory-doc: <...>
  report: <...>
```

`_lib.sh` đọc `instance` và `check-entry` từ đây để đóng dấu vào mỗi dòng `checks.jsonl`.
`validate.sh` so `schema_version` trong log với giá trị ở đây.

## 5. Version & mismatch

- Nguồn version duy nhất: [`schemas/versions.env`](schemas/versions.env). Đổi ở đó →
  cập nhật bảng §2, `CHANGELOG.md`, và các file `.contract.md` liên quan cùng lúc.
- Quy tắc bump semver: xem `CHANGELOG.md`.
- Khi `schema_version` trong `checks.jsonl` **≠** version framework hiện tại:
  `validate.sh` in cảnh báo (không fail nếu chỉ khác *minor/patch*). Migration ghi ở `CHANGELOG.md`.
- Instance cũ giữ nguyên dữ liệu + version cũ; framework mới phải đọc được dữ liệu cũ
  (hoặc cung cấp script migrate).
