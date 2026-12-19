"""Local gate. Python 3.10+, no dependencies."""
from pathlib import Path
import os, shutil, subprocess, sys, re
root = Path(__file__).resolve().parents[1]
godot = os.getenv("GODOT") or shutil.which("godot") or shutil.which("godot4")
if not godot:
    sys.exit("Set GODOT to the full path of the Godot 4.7.2 console executable.")
def run(*args, require=None):
    p = subprocess.run([godot, *args], cwd=root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       encoding="utf-8", errors="replace", timeout=120)
    print(p.stdout, flush=True)
    if p.returncode or re.search(r"(SCRIPT ERROR:|SHADER ERROR:|ERROR:|^FAIL |instances were leaked)",p.stdout,re.M) or (require and require not in p.stdout):
        sys.exit(f"Gate failed: {args} exit={p.returncode} (0x{p.returncode & 0xffffffff:08X})")
run("--version",require="4.7.2.stable")
# Keep the arena out of editor shutdown during the asset scan. The next
# invocation still opens the real main scene, including the imported skins.
run("--headless","--import","res://tests/import.tscn")
run("--headless","--quit-after","12")
run("--headless","--script","tests/suite.gd",require="failed=0")
run("--headless","--script","tests/knight_motion.gd",require="faults=0")
run("--headless","--script","tests/hero_motion.gd",require="HERO_MOTION cases=26 faults=0")
run("--headless","--script","tests/weapon_arts.gd",require="WEAPON_ARTS cases=24 faults=0")
run("--headless","--script","tests/impact.gd",require="IMPACT cases=45 faults=0")
run("--headless","--script","tests/bench.gd","--","--smoke",require="No samples exported")
print("Local checks passed. GPU, audio output, Windows and playtest gates are separate.")
