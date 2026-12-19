"""Correlate release frame spikes with coarse process samples. No per-frame GPU claims."""
from bisect import bisect_left, bisect_right
import csv
from math import ceil
from pathlib import Path
import sys

TARGETS = {"dragon": (944, 1899), "empress": (4278,)}
RADIUS = 8


def percentile(values, fraction):
    return sorted(values)[ceil(len(values)*fraction)-1]


def read_samples(path):
    with path.open(newline="") as f:
        samples = [{k: int(v) if v else None for k, v in row.items()} for row in csv.DictReader(f)]
    if len(samples) < 2 or any(a["qpc_us"] >= b["qpc_us"] or a["visible_bytes"] > b["visible_bytes"]
                               for a, b in zip(samples, samples[1:])):
        raise ValueError("Missing samples or non-monotonic system trace")
    return samples


def align(path, samples):
    # Godot writes buffered CSV blocks. Use the last COMPLETE line visible at
    # each growing file size. Even the smallest observed lag is an upper bound
    # on clock offset, not synchronization with display scanout.
    anchors = []
    with path.open("rb") as f:
        length = f.seek(0, 2)
        previous = 0
        for row in samples:
            end = row["visible_bytes"]
            if end > length:
                raise ValueError("Trace refers to a larger frame file")
            if end == previous:
                continue
            previous = end
            start = max(0, end-2048)
            f.seek(start)
            lines = f.read(end-start).split(b"\n")
            if len(lines) < 3:
                continue
            stamp = int(lines[-2].split(b",", 1)[0])
            anchors.append(row["qpc_us"] + row["read_us"] - stamp)
    if len(anchors) < 2:
        raise ValueError("No usable clock anchors")
    offset = min(anchors)
    print("clock anchors", len(anchors), "offset_us", offset,
          "lag_p01_us", percentile(anchors, .01)-offset, "lag_p50_us", percentile(anchors, .5)-offset)
    return offset


def windows(path):
    targets = {}
    spikes = []
    with path.open(newline="") as f:
        for row in csv.DictReader(f):
            duration = int(row["frame_us"])
            if duration > 50000:
                spikes.append(("spike", row))
            for tick in TARGETS.get(row["scene"], ()):
                if abs(int(row["tick"])-tick) <= RADIUS:
                    key = (row["scene"], int(row["pass"]), tick)
                    if key not in targets or duration > int(targets[key]["frame_us"]):
                        targets[key] = row
    expected = {(scene, lap, tick) for scene, ticks in TARGETS.items() for lap in range(4) for tick in ticks}
    if set(targets) != expected:
        raise ValueError(f"Missing or extra tour windows: {expected ^ set(targets)}")
    return [(str(k[2]), r) for k, r in targets.items()] + spikes


def delta(records, key, scale=1):
    values = [r[key] for r in records]
    if None in values or any(a > b for a, b in zip(values, values[1:])):
        return ""
    return (values[-1]-values[0])/scale


def summarize(folder):
    samples = read_samples(folder / "system.csv")
    frame_file = folder / "frames.csv"
    offset = align(frame_file, samples)
    clock = [r["qpc_us"]-offset for r in samples]
    gaps = [b-a for a,b in zip(clock, clock[1:])]
    engines = [k for k in samples[0] if k.startswith("gpu")]
    print("samples", len(clock), "interval_us median/p95/max", percentile(gaps, .5),
          percentile(gaps, .95), max(gaps), "read_p95_us", percentile([s["read_us"] for s in samples], .95))
    if not engines:
        print("GPU data unavailable")
    results = []
    for target, row in windows(frame_file):
        end = int(row["us"])
        first = bisect_right(clock, end-int(row["frame_us"]))-1
        last = bisect_left(clock, end)
        fields = ["scene","pass","tick","frame_us","update_us","focus","move","state","action"]
        result = {"target":target, **{k:row[k] for k in fields}}
        metrics = ["span_us","max_gap_us","max_read_us","cpu_ms","page_faults",
                   "read_bytes","write_bytes","working_mib","private_mib"]
        result.update(dict.fromkeys(metrics + [k.replace("_100ns","_ms") for k in engines], ""))
        if first >= 0 and last < len(clock):
            group = samples[first:last+1]
            result.update(span_us=clock[last]-clock[first],
                          max_gap_us=max(gaps[first:last]), max_read_us=max(s["read_us"] for s in group),
                          cpu_ms=delta(group,"cpu_100ns",10000),
                          page_faults=delta(group,"page_faults"), read_bytes=delta(group,"read_bytes"),
                          write_bytes=delta(group,"write_bytes"),
                          working_mib=round(group[-1]["working_bytes"]/2**20, 2),
                          private_mib=round(group[-1]["private_bytes"]/2**20, 2))
            for key in engines:
                result[key.replace("_100ns","_ms")] = delta(group, key, 10000)
        results.append(result)
    with (folder / "windows.csv").open("w", newline="") as f:
        out = csv.DictWriter(f, fieldnames=list(results[0]))
        out.writeheader()
        out.writerows(results)
    print("windows", len(results), "spikes", sum(x["target"]=="spike" for x in results))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: python tools/summarize_profile.py DIRECTORY")
    summarize(Path(sys.argv[1]))
