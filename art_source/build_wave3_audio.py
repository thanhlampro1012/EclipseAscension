import hashlib
import math
import os
import struct
import urllib.request
import wave
import zipfile

ROOT = r"d:\GITHUB\EclipseAscension"
AUDIO_DIR = os.path.join(ROOT, "custom_assets", "audio")
TEMP_DIR = os.path.join(ROOT, "_temp", "downloads")
os.makedirs(AUDIO_DIR, exist_ok=True)
os.makedirs(TEMP_DIR, exist_ok=True)

KENNEY_DIGITAL_URL = "https://raw.githubusercontent.com/mge372585-png/kenney-audio-packs/main/kenney_digital-audio.zip"
RATE = 44100


def download_kenney_digital():
    zpath = os.path.join(TEMP_DIR, "kenney_digital-audio.zip")
    if not os.path.exists(zpath):
        print(f"Downloading {KENNEY_DIGITAL_URL}...")
        req = urllib.request.Request(KENNEY_DIGITAL_URL, headers={"User-Agent": "EclipseAscension/1.0"})
        with urllib.request.urlopen(req, timeout=30) as resp:
            data = resp.read()
        with open(zpath, "wb") as f:
            f.write(data)
    extracted = []
    with zipfile.ZipFile(zpath, "r") as zf:
        names = zf.namelist()
        lic = [n for n in names if "license" in n.lower()]
        print("Kenney Digital license entries:", lic)
        if lic:
            print(zf.read(lic[0]).decode("utf-8", errors="ignore")[:240].strip())
        # Map real CC0 .ogg clips cleanly into custom_assets/audio/
        mapping = {
            "swap.ogg": ["phaseJump3.ogg", "phaserUp4.ogg", "phaseJump2.ogg"],
            "rank_up.ogg": ["powerUp7.ogg", "powerUp8.ogg", "threeTone2.ogg"],
            "card_pick.ogg": ["powerUp12.ogg", "powerUp2.ogg", "highUp.ogg"],
            "reaction.ogg": ["phaserDown3.ogg", "zapThreeToneUp.ogg", "laser9.ogg"],
            "shutter.ogg": ["pepSound1.ogg", "zap1.ogg", "highDown.ogg"],
        }
        lower_lookup = {os.path.basename(n).lower(): n for n in names if n.lower().endswith(".ogg")}
        for dst_name, cands in mapping.items():
            chosen = None
            for c in cands:
                if c.lower() in lower_lookup:
                    chosen = lower_lookup[c.lower()]
                    break
            if chosen:
                dst = os.path.join(AUDIO_DIR, dst_name)
                with open(dst, "wb") as out_f:
                    out_f.write(zf.read(chosen))
                extracted.append((dst_name, os.path.basename(chosen), os.path.getsize(dst)))
                print(f"EXTRACTED CC0 SFX: {dst_name} <- {os.path.basename(chosen)} ({os.path.getsize(dst)} B)")
    return extracted


def write_stereo_wav(path, left, right, rate=RATE):
    n = min(len(left), len(right))
    raw = bytearray(n * 4)
    for i in range(n):
        lv = max(-1.0, min(1.0, math.tanh(left[i] * 1.12)))
        rv = max(-1.0, min(1.0, math.tanh(right[i] * 1.12)))
        struct.pack_into("<hh", raw, i * 4, int(lv * 30500.0), int(rv * 30500.0))
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(rate)
        wf.writeframes(bytes(raw))
    print(f"GENERATED WAV: {os.path.basename(path)} ({os.path.getsize(path):,} B, {n/rate:.2f}s stereo)")


def midi_hz(m):
    return 440.0 * (2.0 ** ((m - 69.0) / 12.0))


def synth_boss_bgm_2phase():
    """Compose an original 128 BPM D-minor Dark-Anime Orchestral/Rock 2-Phase Boss BGM!
    Phase 1 (bgm_default.wav): Dramatic strings, sub-bass, taiko percussion & Eclipse harp arpeggios.
    Phase 2 (bgm_phase2.wav): Sample-aligned overdrive guitar chords, double-kick & blazing anime lead!
    Exactly 8 bars @ 128 BPM = 15.000 seconds -> 661,500 samples for seamless loop!"""
    bpm = 128.0
    beat_s = 60.0 / bpm  # 0.46875 s
    bars = 8
    total_beats = bars * 4  # 32 beats
    dur = total_beats * beat_s  # exactly 15.000 s
    n = int(round(dur * RATE))

    p1_l = [0.0] * n
    p1_r = [0.0] * n
    p2_l = [0.0] * n
    p2_r = [0.0] * n

    # 8-bar Dark Anime progression in D minor (MIDI roots & chord tones)
    # Dm -> Bb -> F -> A7 -> Dm -> Gm -> Bb -> A7/C#
    chords = [
        (50, [50, 57, 62, 65, 69]),  # Bar 0: Dm
        (46, [46, 53, 58, 62, 65]),  # Bar 1: Bb
        (41, [41, 48, 53, 57, 60]),  # Bar 2: F
        (45, [45, 52, 57, 61, 64]),  # Bar 3: A
        (50, [50, 57, 62, 65, 69]),  # Bar 4: Dm
        (43, [43, 50, 55, 58, 62]),  # Bar 5: Gm
        (46, [46, 53, 58, 62, 65]),  # Bar 6: Bb
        (45, [45, 52, 57, 61, 67]),  # Bar 7: A7
    ]

    # Heroic anime melody (in 8th notes: 64 steps over 8 bars; None = rest)
    lead_notes = [
        74, None, 77, 76, 74, None, 69, None,  # Bar 0 (Dm)
        70, None, 74, 72, 70, None, 65, None,  # Bar 1 (Bb)
        69, None, 72, 74, 77, None, 76, 74,    # Bar 2 (F)
        73, None, 76, 79, 81, None, 76, None,  # Bar 3 (A)
        86, None, 84, 81, 77, None, 74, None,  # Bar 4 (Dm high)
        79, None, 77, 74, 70, None, 67, None,  # Bar 5 (Gm)
        70, 74, 77, 81, 82, None, 81, 79,      # Bar 6 (Bb soar)
        81, None, 79, 76, 73, 76, 81, None,    # Bar 7 (A7 tension -> resolves to Dm!)
    ]

    # Deterministic LCG noise for crisp snare/hi-hat transients
    rng_state = 133791
    def next_noise():
        nonlocal rng_state
        rng_state = (rng_state * 1664525 + 1013904223) & 0xFFFFFFFF
        return ((rng_state >> 16) / 32767.5) - 1.0

    # Precompute 16th-note grid timing
    step16_s = beat_s * 0.25
    step8_s = beat_s * 0.5

    # Simple 1-pole low-pass state for smooth strings/guitar cabinet tone
    g_lp_l = 0.0
    g_lp_r = 0.0
    sn_lp = 0.0

    for i in range(n):
        t = i / RATE
        beat_f = t / beat_s
        bar = int(beat_f // 4) % bars
        root_m, tones = chords[bar]
        root_hz = midi_hz(root_m - 12)  # Deep orchestral sub-cello root

        # ---- PHASE I LAYER (Orchestral Strings + Eclipse Harp Arp + Taiko Drums) ----
        # 1. Warm Detuned String Pad (smooth stereo width)
        s_l = 0.0
        s_r = 0.0
        for idx, tm in enumerate(tones[:4]):
            f0 = midi_hz(tm)
            det = 1.0 + (0.0028 if idx % 2 == 0 else -0.0028)
            ph1 = math.tau * f0 * t
            ph2 = math.tau * f0 * det * t
            # Rich warm saw-triangle hybrid (band-limited 3 harmonics)
            w1 = math.sin(ph1) + 0.42 * math.sin(2.0 * ph1) + 0.18 * math.sin(3.0 * ph1)
            w2 = math.sin(ph2) + 0.42 * math.sin(2.0 * ph2) + 0.18 * math.sin(3.0 * ph2)
            s_l += w1 * 0.075
            s_r += w2 * 0.075

        # 2. Driving 16th-note Staccato Cello Ostinato + Sub Bass
        s16_idx = int(t / step16_s)
        s16_t = t - s16_idx * step16_s
        ost_env = math.exp(-s16_t * 14.5) * (1.0 if (s16_idx % 4 in [0, 2, 3]) else 0.48)
        ost_hz = root_hz * (2.0 if (s16_idx % 8 == 6) else 1.0)
        ost_sig = (math.sin(math.tau * ost_hz * t) + 0.55 * math.sin(math.tau * ost_hz * 2.0 * t)) * ost_env * 0.24

        # 3. Crystalline Eclipse Harp / Piano Arpeggio (8th notes)
        s8_idx = int(t / step8_s)
        s8_t = t - s8_idx * step8_s
        arp_m = tones[s8_idx % len(tones)] + 12
        arp_hz = midi_hz(arp_m)
        arp_env = math.exp(-s8_t * 7.2) * (1.0 - math.exp(-s8_t * 320.0))
        arp_sig = (math.sin(math.tau * arp_hz * t) + 0.35 * math.sin(math.tau * arp_hz * 2.0 * t)) * arp_env * 0.14
        pan_a = 0.5 + 0.38 * math.sin(s8_idx * 0.9)

        # 4. Cinematic Taiko Kick & Rim Percussion
        beat_t = t - math.floor(beat_f) * beat_s
        kick_hit = (int(beat_f) % 4 in [0, 2]) or (s16_idx % 16 == 14)
        k_t = beat_t if (int(beat_f) % 4 in [0, 2]) else s16_t
        kick = 0.0
        if kick_hit and k_t < 0.18:
            k_ph = math.tau * (42.0 * k_t + 115.0 * (1.0 - math.exp(-34.0 * k_t)) / 34.0)
            kick = math.sin(k_ph) * math.exp(-15.0 * k_t) * 0.42

        nz = next_noise()
        sn_lp = sn_lp * 0.65 + nz * 0.35
        snare = 0.0
        if (int(beat_f) % 4 in [1, 3]) and beat_t < 0.16:
            sn_env = math.exp(-22.0 * beat_t)
            snare = (sn_lp * 0.75 + math.sin(math.tau * 185.0 * beat_t) * 0.35) * sn_env * 0.28

        # Subtle seamless bar-edge envelope (first/last 4ms) so loop click is impossible
        edge = 1.0
        if i < 180:
            edge = i / 180.0
        elif i > n - 180:
            edge = (n - i) / 180.0

        p1_l[i] = (s_l + ost_sig + arp_sig * (1.0 - pan_a) + kick + snare * 0.95) * edge
        p1_r[i] = (s_r + ost_sig + arp_sig * pan_a + kick + snare * 1.05) * edge

        # ---- PHASE II LAYER (Overdrive Rock Power-Chords + Double-Kick + Heroic Anime Lead!) ----
        # 1. Palm-muted Overdrive Guitar Power Chords (Root + Fifth + Octave through tube saturation!)
        g_env = math.exp(-s16_t * 9.0) * (1.0 if (s16_idx % 2 == 0) else 0.55)
        g_hz = midi_hz(root_m)
        g_raw_l = math.sin(math.tau * g_hz * t) + 0.8 * math.sin(math.tau * g_hz * 1.498 * t) + 0.5 * math.sin(math.tau * g_hz * 2.0 * t)
        g_raw_r = math.sin(math.tau * g_hz * 1.004 * t) + 0.8 * math.sin(math.tau * g_hz * 1.503 * t) + 0.5 * math.sin(math.tau * g_hz * 2.005 * t)
        g_drv_l = math.tanh(g_raw_l * 3.4) * g_env * 0.26
        g_drv_r = math.tanh(g_raw_r * 3.4) * g_env * 0.26
        # Warm 4x12 cabinet low-pass filter
        g_lp_l = g_lp_l * 0.72 + g_drv_l * 0.28
        g_lp_r = g_lp_r * 0.72 + g_drv_r * 0.28

        # 2. Soaring Anime Boss Lead Melody (supersaw vibrato synth)
        l_note = lead_notes[s8_idx % len(lead_notes)]
        lead_sig = 0.0
        if l_note is not None:
            l_hz = midi_hz(l_note) * (1.0 + 0.0045 * math.sin(math.tau * 5.8 * t))
            l_env = (1.0 - math.exp(-s8_t * 95.0)) * math.exp(-s8_t * 2.4)
            l_ph = math.tau * l_hz * t
            lead_sig = math.tanh((math.sin(l_ph) + 0.55 * math.sin(2.0 * l_ph) + 0.30 * math.sin(3.0 * l_ph)) * 1.35) * l_env * 0.24

        # 3. Urgent Phase-II Double-Kick & Crisp Hi-Hat Drive
        dk_env = math.exp(-s16_t * 24.0) if (s16_idx % 2 == 0) else 0.0
        dk_ph = math.tau * (48.0 * s16_t + 130.0 * (1.0 - math.exp(-42.0 * s16_t)) / 42.0)
        dk = math.sin(dk_ph) * dk_env * 0.26
        hihat = (nz - sn_lp) * math.exp(-s16_t * 52.0) * (0.14 if s16_idx % 2 == 1 else 0.07)

        p2_l[i] = (g_lp_l * 1.15 + lead_sig * 0.92 + dk + hihat * 0.8) * edge
        p2_r[i] = (g_lp_r * 1.15 + lead_sig * 1.08 + dk + hihat * 1.2) * edge

    write_stereo_wav(os.path.join(AUDIO_DIR, "bgm_default.wav"), p1_l, p1_r)
    write_stereo_wav(os.path.join(AUDIO_DIR, "bgm_phase2.wav"), p2_l, p2_r)


def synth_blade_foley():
    """Crisp 44.1kHz stereo forged-steel sword whoosh & heavy cleave Foley (CC0/Project Original)."""
    rng = 88213
    def rnoise():
        nonlocal rng
        rng = (rng * 1664525 + 1013904223) & 0xFFFFFFFF
        return ((rng >> 16) / 32767.5) - 1.0

    for name, dur, f_hi, f_lo, metallic_ring in [
        ("sword_light.wav", 0.24, 3400.0, 520.0, 1480.0),
        ("sword_heavy.wav", 0.38, 2200.0, 210.0, 920.0),
    ]:
        n = int(RATE * dur)
        l_buf = [0.0] * n
        r_buf = [0.0] * n
        lp1 = 0.0
        lp2 = 0.0
        for i in range(n):
            t = i / RATE
            u = t / dur
            # Swept aerodynamic blade slice whoosh
            env = math.sin(u * math.pi) ** 0.72 * math.exp(-u * 2.4)
            nz = rnoise()
            fc = f_hi * ((f_lo / f_hi) ** u)
            alpha = min(0.95, (math.tau * fc / RATE) / (1.0 + math.tau * fc / RATE))
            lp1 += alpha * (nz - lp1)
            lp2 += (alpha * 0.35) * (lp1 - lp2)
            whoosh = (lp1 - lp2) * 2.8 * env
            # High-carbon steel harmonic shimmer
            steel = (
                0.28 * math.sin(math.tau * metallic_ring * t) * math.exp(-t * 24.0)
                + 0.16 * math.sin(math.tau * metallic_ring * 2.38 * t) * math.exp(-t * 32.0)
                + 0.10 * math.sin(math.tau * metallic_ring * 3.91 * t) * math.exp(-t * 40.0)
            )
            # Subtle stereo sweep left-to-right!
            pan = 0.25 + 0.50 * u
            sig = whoosh + steel
            l_buf[i] = sig * (1.0 - pan * 0.5)
            r_buf[i] = sig * (0.5 + pan * 0.5)
        write_stereo_wav(os.path.join(AUDIO_DIR, name), l_buf, r_buf)


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def dump_hashes():
    print("\n=== SHA-256 MANIFEST FOR ALL NEW CUSTOM_ASSETS ===")
    ca_root = os.path.join(ROOT, "custom_assets")
    for sub in ["weapons", "maps", "bosses", "animations", "audio"]:
        d = os.path.join(ca_root, sub)
        if not os.path.isdir(d):
            continue
        for fn in sorted(os.listdir(d)):
            if fn.endswith(".txt") or fn.startswith("."):
                continue
            p = os.path.join(d, fn)
            if os.path.isfile(p):
                print(f"{sub}/{fn} | {os.path.getsize(p):,} B | {sha256_file(p)}")


if __name__ == "__main__":
    download_kenney_digital()
    synth_boss_bgm_2phase()
    synth_blade_foley()
    dump_hashes()
