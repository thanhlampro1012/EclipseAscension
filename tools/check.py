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
    print(p.stdout)
    if p.returncode or re.search(r"(SCRIPT ERROR:|SHADER ERROR:|ERROR:|^FAIL |instances were leaked)",p.stdout,re.M) or (require and require not in p.stdout):
        sys.exit("Gate failed: " + str(args))
run("--version",require="4.7.2.stable")
run("--headless","--import")
run("--headless","--quit-after","12")
run("--headless","--script","tests/suite.gd",require="failed=0")
run("--headless","--script","tests/bench.gd","--","--smoke",require="No samples exported")
print("Local checks passed. GPU, audio output, Windows and playtest gates are separate.")
