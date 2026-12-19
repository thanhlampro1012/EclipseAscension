"""Summarize one release_bench.ps1 run. Keep every rendered frame, including focus changes."""
from csv import DictReader, writer
from itertools import groupby
from math import ceil
from pathlib import Path
import re
import sys

def percentile(values, fraction):
    return sorted(values)[ceil(fraction * len(values)) - 1]

def summarize(folder):
    log = (folder / "run.log").read_text(encoding="utf-8", errors="replace")
    if "BENCH_END ok=true" not in log:
        raise ValueError(f"Incomplete replay in {folder}")
    controls = {(scene, lap): int(us) for scene, lap, us in
                re.findall(r"^CONTROL (\w+) (\d+) us=(\d+)", log, re.M)}
    with (folder / "process.csv").open() as f:
        samples = list(DictReader(f))
    print(folder.name, "peak working MiB", max(int(s["peak_bytes"]) for s in samples) / 2**20,
          "max dedicated MiB", max((int(s["dedicated_bytes"]) / 2**20 for s in samples
                                   if s["dedicated_bytes"]), default="n/a"))
    with (folder / "frames.csv").open() as f, (folder / "summary.csv").open("w", newline="") as out:
        csv = writer(out)
        csv.writerow("scene,pass,frames,focused,p50_ms,p95_ms,p99_ms,max_ms,max_tick,over50,draws,primitives,control_ms,peak_update_ms,peak_video_mib,peak_texture_mib,voices,last_objects,last_nodes,last_orphans,last_resources,ws_mib,dedicated_mib,private_mib".split(","))
        for (scene, lap), rows in groupby(DictReader(f), lambda r: (r["scene"], r["pass"])):
            group = list(rows)
            last = group[-1]
            def peak(key):
                return max(int(float(r[key])) for r in group)
            slowest = max(group, key=lambda r: int(r["frame_us"]))
            times = [int(r["frame_us"]) for r in group]
            slow = sum(t > 50000 for t in times)
            quantiles = [percentile(times, q)/1000 for q in (.5, .95, .99, 1)]
            # Sample the end of each interval away from the next scene change.
            end_ms = int(last["us"]) / 1000
            start_ms = max(int(group[0]["us"]) / 1000, end_ms - 10000)
            memory = [s for s in samples if start_ms + 500 < int(s["ms"]) < end_ms - 250]
            def typical(key):
                values = [int(s[key]) for s in memory if s.get(key)]
                return round(percentile(values, .5) / 2**20, 3) if values else ""
            result = [scene, lap, len(group), sum(int(r["focus"]) for r in group),
                      *quantiles, slowest["tick"], slow, peak("draws"), peak("primitives"),
                      controls.get((scene, lap), 0)/1000, peak("update_us")/1000,
                      round(peak("video_bytes")/2**20, 3), round(peak("texture_bytes")/2**20, 3),
                      peak("voices"), *[int(float(last[key])) for key in ("objects","nodes","orphans","resources")],
                      typical("working_bytes"), typical("dedicated_bytes"), typical("private_bytes")]
            csv.writerow(result)
            if scene != "retry":
                print(*result[:13], *result[-3:])

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Usage: python tools/summarize_bench.py DIRECTORY [...]")
    for path in sys.argv[1:]:
        summarize(Path(path))
