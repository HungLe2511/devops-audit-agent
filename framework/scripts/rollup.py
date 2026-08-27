#!/usr/bin/env python3
"""rollup.py [instance-name]

Đọc instances/<name>/logs/checks.jsonl (deterministic, KHÔNG diễn giải) và ghi
instances/<name>/logs/coverage.md — bảng độ phủ + danh sách gap ứng viên cho layer 3.

Nếu bỏ tham số: dùng instance trong <repo>/.audit-current.
"""
import json
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

FRAMEWORK_ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = FRAMEWORK_ROOT.parent

STATUSES = ["ok", "partial", "denied", "error", "skipped"]
DOMAINS = ["systemd", "docker", "k8s", "net", "observability", "iac"]


def resolve_instance(arg: str | None) -> Path:
    if arg:
        p = REPO_ROOT / "instances" / arg
        if not p.is_dir():
            sys.exit(f"không có instances/{arg}")
        return p
    cur = REPO_ROOT / ".audit-current"
    if cur.is_file():
        name = cur.read_text().strip()
        p = REPO_ROOT / "instances" / name
        if p.is_dir():
            return p
    sys.exit("không xác định được instance — truyền tên hoặc chạy use-instance.sh")


def main() -> None:
    inst = resolve_instance(sys.argv[1] if len(sys.argv) > 1 else None)
    jsonl = inst / "logs" / "checks.jsonl"
    rows: list[dict] = []
    bad = 0
    if jsonl.is_file():
        for line in jsonl.read_text().splitlines():
            line = line.strip()
            if not line:
                continue
            try:
                rows.append(json.loads(line))
            except json.JSONDecodeError:
                bad += 1

    by_domain_status: dict[str, Counter] = defaultdict(Counter)
    last_run: dict[str, tuple[str, str]] = {}  # domain -> (ts, run_id)
    hosts: set[str] = set()
    runs: set[str] = set()
    gap_candidates: list[dict] = []

    for r in rows:
        d = r.get("domain", "?")
        st = r.get("status", "?")
        by_domain_status[d][st] += 1
        hosts.add(r.get("host", "?"))
        runs.add(r.get("run_id", "?"))
        ts = r.get("ts", "")
        if d not in last_run or ts > last_run[d][0]:
            last_run[d] = (ts, r.get("run_id", "?"))
        if st in ("denied", "error"):
            gap_candidates.append(r)

    domains_seen = [d for d in DOMAINS if d in by_domain_status]
    domains_seen += [d for d in by_domain_status if d not in DOMAINS]

    out = []
    out.append("# Coverage — độ phủ khảo sát")
    out.append("")
    out.append("> File GENERATED bởi `framework/scripts/rollup.py`. Đừng sửa tay.")
    out.append(f"> Instance: `{inst.name}` · Generated: {datetime.now(timezone.utc):%Y-%m-%dT%H:%M:%SZ}")
    out.append(f"> Nguồn: `logs/checks.jsonl` — {len(rows)} dòng hợp lệ"
               + (f", {bad} dòng hỏng (chạy validate.sh)" if bad else ""))
    out.append("")
    out.append("## Tổng quan")
    out.append("")
    out.append(f"- Domain đã khảo sát: **{len(domains_seen)}** — {', '.join(domains_seen) or '(chưa có)'}")
    out.append(f"- Host đã chạm: **{len(hosts)}** — {', '.join(sorted(h for h in hosts if h != '?')) or '(chưa có)'}")
    out.append(f"- Số lần chạy (run_id): **{len(runs)}**")
    out.append(f"- Tổng số check: **{len(rows)}**")
    out.append("")

    out.append("## Bảng domain × trạng thái")
    out.append("")
    out.append("| domain | " + " | ".join(STATUSES) + " | tổng | khảo sát gần nhất |")
    out.append("|" + "---|" * (len(STATUSES) + 3))
    for d in domains_seen:
        c = by_domain_status[d]
        total = sum(c.values())
        cells = " | ".join(str(c.get(s, 0)) for s in STATUSES)
        ts, rid = last_run.get(d, ("", "—"))
        when = f"{ts[:10]} `{rid}`" if ts else "—"
        out.append(f"| {d} | {cells} | {total} | {when} |")
    out.append("")
    not_surveyed = [d for d in DOMAINS if d not in by_domain_status and d != "net"]
    if not_surveyed:
        out.append(f"**Chưa khảo sát:** {', '.join(not_surveyed)}")
        out.append("")

    out.append("## Gap ứng viên (status = denied / error)")
    out.append("")
    if gap_candidates:
        out.append("| domain | check | status | summary | run_id | raw |")
        out.append("|---|---|---|---|---|---|")
        for r in gap_candidates:
            out.append(f"| {r.get('domain','?')} | {r.get('check','?')} | {r.get('status','?')} "
                       f"| {r.get('summary','').replace('|', '/')} | `{r.get('run_id','?')}` | {r.get('raw','?')} |")
    else:
        out.append("_(không có — mọi check đều ok / partial / skipped)_")
    out.append("")
    out.append("> layer3 `system-profiler`: mỗi dòng trên là ứng viên cho `findings/gaps.md`.")
    out.append("")

    dest = inst / "logs" / "coverage.md"
    dest.write_text("\n".join(out) + "\n")
    print(f"✓ {dest.relative_to(REPO_ROOT)}  ({len(rows)} check, {len(domains_seen)} domain, {len(gap_candidates)} gap ứng viên)")


if __name__ == "__main__":
    main()
