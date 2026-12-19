"""Compare paired Look Dev captures and A04 masks. No image processing."""
from collections import defaultdict
from csv import DictReader, writer
from math import ceil
from pathlib import Path
from statistics import median
import sys

ROOT = Path(sys.argv[1])


def table(path):
    with path.open(encoding="utf-8", newline="") as file:
        return list(DictReader(file))


def masks(name):
    ratios = {}
    for file in (ROOT / name).glob("mask-*/overlap.csv"):
        for row in table(file):
            key = file.parent.name, row["mode"], row["face"]
            total, kept, lost = (int(row[x]) for x in ("visible", "retained", "missing"))
            assert key not in ratios and 0 < kept <= total and total-kept == lost, key
            ratios[key] = lost/total
    assert len(ratios) == 144
    worst = max(ratios, key=ratios.get)
    print(name, len(ratios), "worst", worst, "%.3f%%" % (100*ratios[worst]))
    return ratios


def samples(name):
    groups = defaultdict(list)
    for row in table(ROOT / name / "samples.csv"):
        key = row["arena"], row["preset"], row["view"]
        groups[key].append(row)
    return groups


def costs(rows):
    def values(field):
        return sorted(float(r[field]) for r in rows)
    frame, gpu = values("wall_us"), values("gpu_ms")
    assert gpu[0] > 0 and frame[0] > 0
    p95 = ceil(.95*len(rows))-1
    return (int(median(values("draws"))), int(median(values("primitives"))),
            round(median(frame)/1000, 3), round(frame[p95]/1000, 3),
            round(median(gpu), 3), round(gpu[p95], 3))


def compare():
    base = masks("base-mask")
    final = masks(sys.argv[2])
    assert base.keys() == final.keys()
    result = []
    for height in ("720", "1080"):
        a, b = (samples(label+height) for label in ("before", "after"))
        assert a.keys() == b.keys() and len(a) == (9 if height == "720" else 36)
        for key, rows in a.items():
            pair = b[key]
            assert len(rows) == len(pair) == 96
            for i, (x, y) in enumerate(zip(rows, pair)):
                assert x["tick"] == "22" and int(x["sample"]) == i
                assert all(x[k] == y[k] for k in ("camera", "fov", "tick", "sample")), key
            c0, c1 = costs(rows), costs(pair)
            result.append([height, *key, *c0, *c1, *(round(r-l, 3) for l, r in zip(c0, c1))])
            if key[-1] == "play":
                print(height, *key[:2], c0, "->", c1)
    with Path(sys.argv[3]).open("x", encoding="utf-8", newline="") as file:
        output = writer(file, lineterminator="\n")
        fields = ("draws", "primitives", "frame_p50_ms", "frame_p95_ms", "gpu_p50_ms", "gpu_p95_ms")
        output.writerow(["height", "arena", "preset", "view"] +
                        [s+"_"+k for s in ("before", "after", "delta") for k in fields])
        output.writerows(result)
    print("MATCH", len(result), "pairs,", len(result)*96, "samples per build")


if __name__ == "__main__":
    compare()
