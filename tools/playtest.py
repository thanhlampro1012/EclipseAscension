"""Launch a local P01 session with a separate profile and a blank review sheet."""
from datetime import datetime
from pathlib import Path
import hashlib, os, re, shutil, subprocess, sys

root = Path(__file__).resolve().parents[1]
home = Path(os.environ.get("LOCALAPPDATA", root / "build")) / "EclipseAscension"
console = home / "tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
cases = [
    ("T01", "Thử phản và né sớm, sát lúc trúng và muộn. Ghi chế độ trợ lực."),
    ("T02", "Bước qua mép vùng báo, rời tâm Thiên thạch và thử Xuyên nhật sát rìa. Ghi chỗ trúng bất ngờ."),
    ("T03", "Nhảy, chém hai lần rồi bổ gần mép sân. Kiểm tra tiếp đất và số lần trúng."),
    ("T04", "Phản nhát đầu Song trảm. Ở lượt khác, né ngang rồi phản Hồi kiếm. Ghi nhịp chạm và chuyển pha."),
    ("T05", "Nhảy qua sóng, dùng J/X phản kích rồi E/RB khi nút sáng. Lấy bốn ấn rồi trả ba lần. Thử Tận nhật."),
    ("T06", "Bỏ khóa, xoay, khóa lại, lướt xuyên và nhảy sát đá khi boss lao. Ghi lúc mất mục tiêu."),
]

def source_hash():
    files = [root / "project.godot", *sorted((root / "game").rglob("*"))]
    manifest = "".join(f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(root).as_posix()}\n"
                       for p in files if p.is_file())
    return hashlib.sha256(manifest.encode()).hexdigest()

def sheet(digest):
    rows = [f"| {code} | {task} | NOT RUN | NOT RUN | |" for code, task in cases]
    return "\n".join([
        "# P01 · Phiếu thử trực tiếp", "", f"SHA-256 game và project.godot `{digest}`", "",
        "Nhấn T hoặc Y ở sảnh để luyện tập. Esc hoặc Start để tạm dừng. Đóng cửa sổ khi xong.",
        "Đổi từng ô đã thử thành PASS, FAIL hoặc HOLD. Giữ NOT RUN nếu chưa thử.",
        "Nhấn F6 hoặc nhấn cần trái (L3) để đánh dấu lúc chơi hoặc tạm dừng.",
        "Sau khi đóng game, xem các mốc ở cuối phiếu. Mỗi mốc có số trận và tick để tìm trong `game.log`.",
        "Khi thấy lệch nhịp, ghi tên chiêu, nút đã bấm và điều bạn nhìn thấy lúc đó.", "",
        "| Mã | Thao tác | Phím và chuột | Tay cầm | Ghi chú |",
        "|---|---|---|---|---|", *rows, "",
    ])

def mark_rows(text):
    modes = {"play": "Đang chơi", "pause": "Tạm dừng", "ending": "Kết thúc", "result": "Kết quả"}
    pattern = r"^P01 mark match=(\d+) tick=(\d+) key=(F6|L3) mode=(\w+) wind=(.*?) contact=(.+)$"
    rows = []
    for match, tick, key, mode, wind, contact in re.findall(pattern, text, re.M):
        rows.append(f"| {len(rows)+1} | {match} | {tick} | {key} · {modes.get(mode, mode)} | {wind} | {contact} | |")
    return rows

def main():
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8")
    if sys.argv[1:] not in ([], ["--smoke"]):
        sys.exit("python tools/playtest.py [--smoke]")
    smoke = "--smoke" in sys.argv
    preferred = os.getenv("GODOT")
    godot = shutil.which(preferred) if preferred else (str(console) if console.is_file() else shutil.which("godot") or shutil.which("godot4"))
    if not godot:
        sys.exit("Đặt GODOT tới bản console Godot 4.7.2 như README.md.")
    version = subprocess.check_output([godot, "--version"], text=True).strip()
    if not version.startswith("4.7.2.stable"):
        sys.exit(f"Cần Godot 4.7.2 Standard. Đã tìm thấy {version}")
    kind = "P01-smoke" if smoke else "P01"
    folder = home / "review" / f"{kind}-{datetime.now():%Y%m%d-%H%M%S-%f}"
    folder.mkdir(parents=True)
    digest = source_hash()
    print(f"Thư mục {folder}", flush=True)
    if not smoke:
        (folder / "phieu.md").write_text(sheet(digest), encoding="utf-8")
        print("T hoặc Y để luyện tập. Nhấn F6 hoặc nhấn cần trái (L3) để đánh dấu lúc cần xem lại.", flush=True)
    args = [godot, "--script", "tools/playtest.gd", "--", folder.as_posix()]
    if smoke:
        args.insert(1, "--headless")
        args.append("--smoke")
    log = folder / "game.log"
    with log.open("w", encoding="utf-8") as output:
        print(kind, version, digest, file=output, flush=True)
        result = subprocess.run(args, cwd=root, stdout=output, stderr=subprocess.STDOUT,
                                timeout=45 if smoke else None)
    text = log.read_text(encoding="utf-8", errors="replace")
    marks = mark_rows(text)
    if not smoke and marks:
        with (folder / "phieu.md").open("a", encoding="utf-8") as output:
            print("\n\n## Mốc đã đánh dấu\n", file=output)
            print("| Mốc | Trận | Tick | Khi bấm | Chiêu đang báo | Đòn boss đã ra gần nhất | Nhận xét |", file=output)
            print("|---|---|---|---|---|---|---|", *marks, sep="\n", file=output)
    if (result.returncode or "P01 pads=" not in text
            or (smoke and ("P01 smoke OK" not in text
                           or text.count("P01 echo_press device=keyboard ") != 1
                           or text.count("P01 echo_press device=pad ") != 1
                           or text.count("P01 echo_start ") != 1
                           or text.count(" event=echo ") != 1
                           or text.count("P01 defense_press ") != 1
                           or "P01 defense_press device=pad match=3 after_tick=0 command=parry " not in text
                           or text.count("P01 parry_start ") != 1
                           or "P01 parry_start match=3 tick=3\n" not in text
                           or "P01 tick=3 event=hurt action=parry boss=ring " not in text
                           or marks != ["| 1 | 3 | 4 | F6 · Đang chơi | — | Vỡ vành nhật (tick 3) | |",
                                        "| 2 | 3 | 4 | L3 · Tạm dừng | — | Vỡ vành nhật (tick 3) | |"]))
            or re.search(r"ERROR:|instances were leaked", text)):
        sys.exit(f"Lỗi khi chạy P01. Xem {log}")
    print("Tự kiểm P01 hoàn tất." if smoke else f"Phiếu thử tại {folder / 'phieu.md'}")

if __name__ == "__main__":
    main()
