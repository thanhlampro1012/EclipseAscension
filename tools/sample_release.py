"""Sample one running release benchmark on Windows without changing the game."""
import csv
import ctypes as c
from ctypes import wintypes as w
import os
from pathlib import Path
import re
import sys
import time

kernel = c.WinDLL("kernel32", use_last_error=True)
pdh = c.WinDLL("pdh")
kernel.OpenProcess.restype = w.HANDLE


class Memory(c.Structure):
    _fields_ = [("size", w.DWORD), ("faults", w.DWORD)] + [
        (name, c.c_size_t) for name in ("peak_ws", "ws", "peak_paged", "paged",
                                       "peak_pool", "pool", "swap", "peak_swap", "private")]


class RawCounter(c.Structure):
    _fields_ = [("status", w.DWORD), ("stamp", w.FILETIME), ("value", c.c_longlong),
                ("second", c.c_longlong), ("count", w.DWORD)]


def gpu_counters(query, pid):
    # Expand once after renderer initialization. Only add this process's 3D engines.
    pattern = r"\GPU Engine(*)\Running Time"
    length = w.DWORD()
    pdh.PdhExpandWildCardPathW(None, pattern, None, c.byref(length), 0)
    if not length.value:
        return []
    names = c.create_unicode_buffer(length.value * 2)
    length.value = len(names)
    if pdh.PdhExpandWildCardPathW(None, pattern, names, c.byref(length), 0):
        return []
    counters = []
    for name in names[:].split("\0"):
        if not re.search(rf"\(pid_{pid}_.*_engtype_(3D|Graphics)\)", name, re.I):
            continue
        counter = w.HANDLE()
        if not pdh.PdhAddCounterW(query, name, 0, c.byref(counter)):
            print("GPU", name, flush=True)
            counters.append(counter)
    return counters


def read_gpu(query, counters):
    if not counters or pdh.PdhCollectQueryData(query):
        return [""] * len(counters)
    result = []
    for counter in counters:
        raw = RawCounter()
        status = pdh.PdhGetRawCounterValue(counter, None, c.byref(raw))
        result.append(raw.value if not status and raw.status in (0, 1) else "")
    return result


def frame_path(folder, pid):
    log = (folder / "run.log").read_text(encoding="utf-8", errors="replace")
    match = re.search(rf"directory=user://(release-\d+-{pid})/", log)
    if match:
        return Path(os.environ["APPDATA"]) / "Godot/app_userdata/Eclipse Ascension" / match[1] / "frames.csv"


def clock_us():
    return time.perf_counter_ns() // 1000


def sample(pid, folder):
    # Query and wait rights only. No access to game memory or input.
    process = w.HANDLE(kernel.OpenProcess(0x100000 | 0x1000, False, pid))
    if not process:
        raise c.WinError(c.get_last_error())
    query = w.HANDLE()
    try:
        for _ in range(300):
            if kernel.WaitForSingleObject(process, 100) != 258:
                break
            frames = frame_path(folder, pid)
            if frames and frames.is_file():
                break
        else:
            raise RuntimeError("Timed out waiting for the release CSV")
        if kernel.WaitForSingleObject(process, 0) != 258:
            raise RuntimeError("Game exited before sampling")
        counters = gpu_counters(query, pid) if not pdh.PdhOpenQueryW(None, 0, c.byref(query)) else []
        times = (c.c_ulonglong * 4)()
        memory = Memory(c.sizeof(Memory))
        io = (c.c_ulonglong * 6)()
        with frames.open("rb", buffering=0) as source, (folder / "system.csv").open("x", newline="") as out:
            rows = csv.writer(out)
            rows.writerow(["qpc_us", "read_us", "visible_bytes", "cpu_100ns", "page_faults",
                           "working_bytes", "private_bytes", "read_bytes", "write_bytes",
                           *[f"gpu{i}_100ns" for i in range(len(counters))]])
            while kernel.WaitForSingleObject(process, 25) == 258:
                begin = clock_us()
                size = os.fstat(source.fileno()).st_size
                if not (kernel.GetProcessTimes(process, *[c.byref(times, i*8) for i in range(4)])
                        and kernel.K32GetProcessMemoryInfo(process, c.byref(memory), memory.size)
                        and kernel.GetProcessIoCounters(process, c.byref(io))):
                    if kernel.WaitForSingleObject(process, 0) == 0:
                        break
                    raise c.WinError(c.get_last_error())
                gpu = read_gpu(query, counters)
                rows.writerow([begin, clock_us()-begin, size, times[2]+times[3], memory.faults,
                               memory.ws, memory.private, io[3], io[4], *gpu])
        print("SYSTEM_DONE", len(counters))
    finally:
        if query:
            pdh.PdhCloseQuery(query)
        kernel.CloseHandle(process)


if __name__ == "__main__":
    sample(int(sys.argv[1]), Path(sys.argv[2]))
