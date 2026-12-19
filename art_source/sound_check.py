"""Check 60 Hz Godot Movie Maker captures and export lossless listening copies."""
import argparse
import csv
import math
import struct
import sys
import wave
from array import array
from pathlib import Path

BLOCK = 1600  # 800 stereo sample pairs per video frame
BOSSES = ("knight", "dragon", "empress")


def read_pcm(path):
    pcm = array("h")
    with path.open("rb") as src:
        header = src.read(332)
        if header[328:] != b"movi" or struct.unpack_from("<II", header, 128) != (1, 60):
            raise ValueError(f"Expected a 60 fps Godot AVI in {path}")
        if struct.unpack_from("<HHIIHH", header, 304) != (1, 2, 48000, 192000, 4, 16):
            raise ValueError("Expected stereo PCM16 at 48 kHz")
        frames = 0
        while True:
            tag, size = struct.unpack("<4sI", src.read(8))
            if tag == b"idx1":
                break
            if tag.startswith(b"00"):
                frames += 1
                src.seek(size, 1)
            elif tag.startswith(b"01") and size == BLOCK * 2:
                pcm.frombytes(src.read(size))
            else:
                raise ValueError((tag, size))
            src.seek(size % 2, 1)
    assert frames > 0 and frames * BLOCK == len(pcm), path
    if sys.byteorder != "little":
        pcm.byteswap()
    assert max(pcm) < 32767 and min(pcm) > -32768, f"PCM at full scale in {path}"
    print(path.stem, frames, "frames", min(pcm), max(pcm), db(pcm), "dBFS RMS")
    return pcm


def db(pcm):
    return round(10 * math.log10(sum(v * v for v in pcm) / len(pcm) / 32768**2), 2)


def rows(path):
    with path.open(encoding="utf-8-sig", newline="") as src:
        return list(csv.DictReader(src))


def check_mix(root, pcm):
    trace = root / "trial" / "trace.csv"
    assert trace.read_bytes() == (root / "before" / "trace.csv").read_bytes()
    mix = rows(root / "trial" / "mix.csv")
    assert len(mix) == len(rows(trace)) == 1358
    at = {(r["boss"], r["case"], int(r["step"])): r for r in mix}
    for case, step, voices in [
        ("parry", 54, "98+parry"), ("early", 54, "98+hurt"), ("miss", 54, "98"),
        ("break", 54, "slash+hit+break"), ("charge", 18, "totality"), ("dash", 8, "dash"),
        ("lane", 98, "69+parry"), ("lane", 127, "quench+hit"), ("glass", 33, "slash+glass"),
    ]:
        boss = {"lane": "dragon", "glass": "empress"}.get(case, "knight")
        assert at[boss, case, step]["voices"] == voices, case
    for boss, case in zip(BOSSES, ("parry", "lane", "glass")):
        for t, level in [(1, -10), (11, -6)]:
            r = at[boss, case, t]
            assert float(r["music_db"]) == level and float(r["ambient_db"]) == level - 6
        shift = {t: at[boss, "shift", t] for t in range(1, 195)}
        assert shift[26]["voices"] == "totality+shift_" + boss
        assert float(shift[65]["wings"]) > 0.999
        assert shift[90]["paused"] == "true" and shift[110]["paused"] == "false"
        assert shift[121]["enabled"] == "false" and shift[144]["enabled"] == "true"
        assert float(shift[170]["wings"]) == 0
        start = int(shift[1]["frame"])
        for lo, hi, audible in [(105, 116, True), (126, 140, False), (151, 166, True), (175, 191, True)]:
            assert any(pcm[(start + lo) * BLOCK:(start + hi) * BLOCK]) == audible, (boss, lo)
    print("Identical gameplay trace, 1358 steps. Cues, ducking, pause, F3 and rematches OK.")


def check_layers(root, pcm):
    index = {}
    total = 0
    for r in rows(root / "layers.csv"):
        assert int(r["frame"]) == total and r["name"] not in index
        index[r["name"]] = total
        total += int(r["count"])
    assert len(pcm) == (total + 1) * BLOCK
    assert sum(name.startswith("warn-") for name in index) == 12

    # Movie Maker starts the first block at frame - 1 for this frame_post_draw script.
    def cut(first, end=None):
        start = (index[first] - 1) * BLOCK
        stop = (index[end] - 1) * BLOCK if end else len(pcm)
        return pcm[start:stop]

    full = max(map(abs, cut("parry", "break")))
    half = max(map(abs, cut("parry-half", "parry-muted")))
    assert full > 0 and abs(full - 2 * half) <= 2 and not any(cut("parry-muted", "menu"))
    print("Parry peaks at 100%, 50%, 0%:", full, half, 0)
    for name in (*BOSSES, "wind"):
        # Compare two windows after the loop point, allowing for resampling drift.
        def rms(lag, offset):
            start = (index[name] * 800 + offset) * 2
            distance = 2 * (1280 * 800 + lag)
            return math.sqrt(sum((pcm[i] - pcm[i + distance])**2
                                 for i in range(start, start + 16000, 32)) / 500)

        lag = min(range(-512, 513), key=lambda d: rms(d, 6000))
        errors = [rms(lag, p) for p in (6000, 36000)]
        assert abs(lag) < 48 and max(errors) < 40, (name, lag, errors)
        if name != "wind":
            assert rms(lag, 87000) > 100, "missing phase layer"
        print(name, "lag", lag, "RMS errors", *(round(e, 1) for e in errors))
    return {"music-knight": cut("knight", "dragon"), "music-dragon": cut("dragon", "empress"),
            "music-empress": cut("empress", "wind"), "ambient": cut("wind", "dash"),
            "combat": cut("dash", "parry-half"), "ui": cut("menu")}


def check_contacts(movie, trace):
    pcm = read_pcm(movie)
    cases = rows(trace)
    assert len(cases) == 704 and len(pcm) == 1049 * BLOCK
    hits = [r for r in cases if "hit" in r["events"] or "strike" in r["events"]]
    assert len(hits) == 7
    for r in hits:
        k = (int(r["frame"]) + 7) * BLOCK  # eight warm-up frames, first block at -1
        assert not any(pcm[k - BLOCK:k]) and any(pcm[k:k + BLOCK]), r["case"]
    print(movie.stem, "7 PCM onsets OK")
    return cases


def compare_contacts(current, reference):
    for r, old in zip(current, reference):
        # The integrated Q uses a single transient for totality+hit, then shift.
        if r["case"] == "Q-shift" and r["tick"] == "26":
            assert old["voices"] == "3"
            old["voices"] = "2"
        for key in r:
            assert r[key] == old[key], (r["case"], r["tick"], key)
    print("A04 and integrated T10 agree across 704 rows with the expected Q voice change.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    parser.add_argument("out", type=Path, nargs="?", help="new directory for listening copies")
    parser.add_argument("--a04", type=Path)
    args = parser.parse_args()
    contacts = check_contacts(args.root / "contacts.avi", args.root / "contacts" / "T10.csv")
    if args.a04:
        compare_contacts(contacts, check_contacts(args.a04 / "T10.avi", args.a04 / "T10.csv"))
    before = read_pcm(args.root / "before.avi")
    mix = read_pcm(args.root / "trial.avi")
    assert len(mix) == len(before) == 1359 * BLOCK
    check_mix(args.root, mix)
    clips = check_layers(args.root, read_pcm(args.root / "layers.avi"))
    clips["mix"] = mix
    clips["mix-mono"] = array("h", ((l + r) // 2 for l, r in zip(mix[::2], mix[1::2])))
    print("Digital mono", db(clips["mix-mono"]), "dBFS RMS")
    if args.out is None:
        return
    args.out.mkdir()
    for name, samples in clips.items():
        with wave.open(str(args.out / (name + ".wav")), "wb") as dest:
            dest.setparams((1 if name == "mix-mono" else 2, 2, 48000, 0, "NONE", ""))
            dest.writeframes(samples.tobytes())


if __name__ == "__main__":
    main()
