"""Show eligible work for one GPT-6.3 Astra session. Read only, no network."""
import csv
from pathlib import Path
import sys

TASKS = Path(__file__).resolve().parents[1] / "planning" / "BACKLOG.csv"
DONE = {"baseline", "implemented", "done"}
OPEN = {"active": 0, "next": 1, "ready": 2, "planned": 3}

def candidates(rows):
    by_id = {}
    for row in rows:
        key = row["id"]
        if not key or key in by_id:
            raise ValueError(f"ID thiếu hoặc trùng: {key}")
        if row["owner"] != "GPT-6.3 Astra" or row["effort"] not in {"High", "XHigh"}:
            raise ValueError(f"{key}: sai mô hình hoặc mức suy luận")
        if row["status"] not in DONE | set(OPEN) | {"held", "blocked"}:
            raise ValueError(f"{key}: trạng thái không hợp lệ")
        by_id[key] = row
    if sum(r["status"] == "active" for r in rows) > 1:
        raise ValueError("Chỉ một công việc active mỗi lần")
    seen, visiting = set(), set()
    def check(key):
        if key in seen:
            return
        if key not in by_id or key in visiting:
            raise ValueError(f"Phụ thuộc thiếu hoặc có vòng lặp: {key}")
        visiting.add(key)
        for dep in filter(None, by_id[key]["depends_on"].split("+")):
            check(dep)
        visiting.remove(key)
        seen.add(key)
    for key in by_id:
        check(key)
    ready = []
    for row in rows:
        deps = list(filter(None, row["depends_on"].split("+")))
        satisfied = all(by_id[dep]["status"] in DONE for dep in deps)
        if not satisfied and row["status"] in DONE | {"active"}:
            raise ValueError(f"{row['id']}: chưa thỏa điều kiện tiên quyết")
        if satisfied and row["status"] in OPEN:
            ready.append(row)
    return sorted(ready, key=lambda r: (OPEN[r["status"]], r["priority"]))

def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    with TASKS.open(encoding="utf-8-sig", newline="") as file:
        rows = list(csv.DictReader(file))
    ready = candidates(rows)
    print(f"GPT-6.3 Astra | {len(rows)} công việc | Mức suy luận gợi ý")
    for i, row in enumerate(ready):
        print(f"{'>' if i == 0 else ' '} {row['id']} [{row['effort']}]  {row['work']}")
    if ready:
        print("Cần đạt:", ready[0]["acceptance"])
        print("Bằng chứng:", ready[0]["evidence"])
    else:
        print("Chưa có việc sẵn sàng. Xem SESSION.md và ACCEPTANCE.md trong planning.")

if __name__ == "__main__":
    main()
