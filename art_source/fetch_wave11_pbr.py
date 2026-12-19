"""Fetch CC0 1.0 1K PBR textures from Poly Haven API for Wave 11.

Saves 15 JPG files under game/assets/pbr/, verifies non-empty 1024x1024 JPEGs,
and prints a Markdown table with exact byte sizes and SHA-256 hashes for
custom_assets/LICENSES.md.
"""

from __future__ import annotations

import hashlib
import json
import os
import struct
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "game" / "assets" / "pbr"
UA = "EclipseAscension-AssetTool/1.0"

TARGETS: list[tuple[str, str, list[tuple[str, str]]]] = [
    (
        "dark_rock",
        "dark_rock",
        [("Diffuse", "diff"), ("nor_gl", "nor_gl"), ("arm", "arm")],
    ),
    (
        "japanese_stone_wall",
        "japanese_stone",
        [("Diffuse", "diff"), ("nor_gl", "nor_gl"), ("arm", "arm")],
    ),
    (
        "patterned_slate_tiles",
        "slate_tiles",
        [("Diffuse", "diff"), ("nor_gl", "nor_gl"), ("arm", "arm")],
    ),
    (
        "snow_02",
        "snow_02",
        [("Diffuse", "diff"), ("nor_gl", "nor_gl"), ("arm", "arm")],
    ),
    (
        "metal_plate",
        "metal_plate",
        [("nor_gl", "nor_gl"), ("arm", "arm")],
    ),
    (
        "fabric_leather_02",
        "fabric_leather",
        [("nor_gl", "nor_gl")],
    ),
]


def jpeg_size(data: bytes) -> tuple[int, int]:
    """Read (width, height) from JPEG SOF marker without external deps."""
    if data[:2] != b"\xff\xd8":
        raise ValueError("Not a JPEG file")
    i = 2
    n = len(data)
    while i < n:
        if data[i] != 0xFF:
            i += 1
            continue
        while i < n and data[i] == 0xFF:
            i += 1
        if i >= n:
            break
        marker = data[i]
        i += 1
        if marker in (0xD8, 0xD9):
            continue
        if marker == 0xDA:
            break
        if i + 2 > n:
            break
        seg_len = struct.unpack(">H", data[i : i + 2])[0]
        if marker in (0xC0, 0xC1, 0xC2):
            h, w = struct.unpack(">HH", data[i + 3 : i + 7])
            return w, h
        i += seg_len
    raise ValueError("Could not find JPEG dimensions")


def http_get(url: str, timeout: int = 30) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    rows: list[tuple[str, str, str, int, str]] = []
    total_bytes = 0

    for slug, prefix, map_specs in TARGETS:
        meta_url = f"https://api.polyhaven.com/files/{slug}"
        meta = json.loads(http_get(meta_url, timeout=20).decode("utf-8"))
        for api_key, suffix in map_specs:
            info = meta.get(api_key, {}).get("1k", {}).get("jpg")
            if not info or "url" not in info:
                raise RuntimeError(f"Missing 1k jpg for {slug}/{api_key}")
            dl_url = info["url"]
            expected_md5 = info.get("md5")
            out_name = f"{prefix}_{suffix}.jpg"
            out_path = OUT_DIR / out_name
            data = http_get(dl_url, timeout=45)
            if not data:
                raise RuntimeError(f"Empty download for {out_name}")
            if expected_md5:
                got_md5 = hashlib.md5(data).hexdigest()
                if got_md5 != expected_md5:
                    raise RuntimeError(f"MD5 mismatch for {out_name}: {got_md5} != {expected_md5}")
            w, h = jpeg_size(data)
            if (w, h) != (1024, 1024):
                raise RuntimeError(f"Unexpected dimensions for {out_name}: {w}x{h}")
            out_path.write_bytes(data)
            sha = hashlib.sha256(data).hexdigest()
            total_bytes += len(data)
            rows.append((out_name, slug, api_key, len(data), sha))
            print(f"OK {out_name:28s} {w}x{h}  {len(data):>8,d} B  sha256={sha[:12]}...")

    print(f"\nFETCHED {len(rows)} files, total={total_bytes:,d} B ({total_bytes / (1024*1024):.2f} MiB)")
    print("\n--- MARKDOWN ROWS ---")
    for out_name, slug, api_key, sz, sha in rows:
        print(
            f"| `game/assets/pbr/{out_name}` | Poly Haven PBR 1K `{slug}` (`{api_key}`) "
            f"| Poly Haven | CC0 1.0 Universal (Public Domain) "
            f"| https://polyhaven.com/a/{slug} | {sz:,d} B | `{sha}` |"
        )


if __name__ == "__main__":
    main()
