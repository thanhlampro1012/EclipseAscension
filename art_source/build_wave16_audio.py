import hashlib
import os
import urllib.parse
import urllib.request
import zipfile

ROOT = r"d:\GITHUB\EclipseAscension"
AUDIO_DIR = os.path.join(ROOT, "custom_assets", "audio")
TEMP_DIR = os.path.join(ROOT, "_temp", "downloads")
os.makedirs(AUDIO_DIR, exist_ok=True)
os.makedirs(TEMP_DIR, exist_ok=True)

IMPACT_ZIP_URL = "https://raw.githubusercontent.com/mge372585-png/kenney-audio-packs/main/kenney_impact-sounds.zip"
RPG_RAW_BASE = "https://raw.githubusercontent.com/Boyquotes/kenney-rpg-audio-for-godot/main/addons/kenney%20rpg%20audio/"

IMPACT_MAP = {
    "step_stone.ogg": "footstep_concrete_000.ogg",
    "step_stone_2.ogg": "footstep_concrete_001.ogg",
    "step_snow.ogg": "footstep_snow_000.ogg",
    "step_snow_2.ogg": "footstep_snow_001.ogg",
    "hit_alt.ogg": "impactMetal_heavy_002.ogg",
    "parry_alt.ogg": "impactBell_heavy_003.ogg",
    "block_alt.ogg": "impactPlate_heavy_003.ogg",
    "hurt_alt.ogg": "impactPunch_heavy_001.ogg",
    "armor_clang_2.ogg": "impactPlate_medium_002.ogg",
}

RPG_MAP = {
    "sheathe_click.ogg": "draw_knife_1.ogg",
    "sheathe_click_2.ogg": "draw_knife_2.ogg",
    "wing_flap.ogg": "cloth_1.ogg",
    "wing_flap_2.ogg": "cloth_2.ogg",
    "armor_clang.ogg": "metal_latch.ogg",
    "slash_draw.ogg": "knife_slice.ogg",
}


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    rows = []

    imp_zip = os.path.join(TEMP_DIR, "kenney_impact-sounds.zip")
    if not os.path.exists(imp_zip):
        req = urllib.request.Request(IMPACT_ZIP_URL, headers={"User-Agent": "EclipseAscension/1.0"})
        with urllib.request.urlopen(req, timeout=30) as r:
            with open(imp_zip, "wb") as f:
                f.write(r.read())

    with zipfile.ZipFile(imp_zip, "r") as zf:
        lookup = {os.path.basename(n).lower(): n for n in zf.namelist() if n.lower().endswith(".ogg")}
        for dst_name, src_name in IMPACT_MAP.items():
            src_key = lookup.get(src_name.lower())
            if not src_key:
                raise RuntimeError(f"Missing {src_name} in impact-sounds zip")
            dst = os.path.join(AUDIO_DIR, dst_name)
            data = zf.read(src_key)
            if not data.startswith(b"OggS"):
                raise RuntimeError(f"Invalid Ogg header for {src_name}")
            with open(dst, "wb") as f:
                f.write(data)
            rows.append((
                f"audio/{dst_name}",
                f"Kenney Impact Sounds v1.0 ({src_name})",
                "Kenney (www.kenney.nl)",
                "CC0 1.0 Universal (Public Domain)",
                "https://kenney.nl/assets/impact-sounds",
                os.path.getsize(dst),
                sha256_file(dst),
            ))

    for dst_name, src_name in RPG_MAP.items():
        url = RPG_RAW_BASE + urllib.parse.quote(src_name)
        req = urllib.request.Request(url, headers={"User-Agent": "EclipseAscension/1.0"})
        with urllib.request.urlopen(req, timeout=30) as r:
            data = r.read()
        if not data.startswith(b"OggS"):
            raise RuntimeError(f"Invalid Ogg header for {src_name} from {url}")
        dst = os.path.join(AUDIO_DIR, dst_name)
        with open(dst, "wb") as f:
            f.write(data)
        rows.append((
            f"audio/{dst_name}",
            f"Kenney RPG Audio v1.0 ({src_name})",
            "Kenney (www.kenney.nl)",
            "CC0 1.0 Universal (Public Domain)",
            "https://kenney.nl/assets/rpg-audio",
            os.path.getsize(dst),
            sha256_file(dst),
        ))

    print(f"WAVE16B_AUDIO_EXTRACTED count={len(rows)}")
    for fn, name, author, lic, url, sz, digest in rows:
        print(f"| `{fn}` | {name} | {author} | {lic} | {url} | {sz:,} B | `{digest}` |")


if __name__ == "__main__":
    main()
