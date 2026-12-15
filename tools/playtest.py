"""Launch a local P01 session with a separate profile and a blank review sheet."""
from datetime import datetime
from pathlib import Path
import hashlib, os, re, shutil, subprocess, sys

root = Path(__file__).resolve().parents[1]
home = Path(os.environ.get("LOCALAPPDATA", root / "build")) / "EclipseAscension"
console = home / "tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
cases = [
    ("T01", "Thử phản và né sớm, sát lúc trúng và muộn. Ghi chế độ trợ lực."),
    ("T02", "Bước ra vào mép vùng báo đòn và rời tâm thiên thạch. Ghi chỗ trúng bất ngờ."),
    ("T03", "Nhảy, chém hai lần rồi bổ gần mép sân. Kiểm tra tiếp đất và số lần trúng."),
    ("T04", "Phản rồi thử né nhát đầu Song trảm ở lượt khác. Quan sát nhát nối và chuyển pha."),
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
        "Ghi số trận, tick gần nhất trong `game.log`, lỗi input, mất khóa hoặc kẹt game.", "",
        "| Mã | Thao tác | Phím và chuột | Tay cầm | Ghi chú |",
        "|---|---|---|---|---|", *rows, "",
    ])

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
        print("Vào luyện tập bằng T hoặc Y. Ghi nhận xét vào phieu.md sau khi chơi.", flush=True)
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
    if (result.returncode or "P01 pads=" not in text
            or (smoke and ("P01 smoke OK" not in text
                           or text.count("P01 echo_press device=keyboard ") != 1
                           or text.count("P01 echo_press device=pad ") != 1
                           or text.count("P01 echo_start ") != 1
                           or text.count(" event=echo ") != 1))
            or re.search(r"ERROR:|instances were leaked", text)):
        sys.exit(f"Lỗi khi chạy P01. Xem {log}")
    print("Tự kiểm P01 hoàn tất." if smoke else f"Phiếu thử tại {folder / 'phieu.md'}")

if __name__ == "__main__":
    main()
