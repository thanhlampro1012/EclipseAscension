"""
Wave-5A (Direction Q) — Multi-Theme 2-Phase Boss BGM & Combat Synergy SFX Builder
Generates 3 new sample-aligned 2-Phase Boss BGM pairs (joining bgm_default/bgm_phase2 for 4 distinct themes)
plus 4 high-impact combat SFX in 44.1 kHz 16-bit Stereo PCM WAV inside custom_assets/audio/:
  - bgm_crimson.wav / bgm_crimson_p2.wav : 136 BPM Hirajoshi Shamisen-Rock + Taiko (shogun, fox, duelist)
  - bgm_storm.wav   / bgm_storm_p2.wav   : 128 BPM Epic Blizzard Brass/Strings + Thunder (kirin, sky_wyvern, storm, dragon)
  - bgm_void.wav    / bgm_void_p2.wav    : 120 BPM Cosmic Ophanim Bells + Industrial Synth (eldritch, empress, behemoth, archon, arachnid, titan, construct)
  - matrix_slow.wav                      : Witch-Time pitch-dive & spatial glass shimmer
  - team_burst.wav                       : 3-VRM synchronized triple chord + blade eruption
  - core_break.wav                       : Crystalline boss core shatter + deep sub impact
  - relic_equip.wav                      : Ancient Eclipse Relic crystalline chime

100% original procedural audio synthesis (deterministic seed, zero paid assets).
"""
import hashlib
import math
import os
import random
import struct
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO_DIR = os.path.join(ROOT, "custom_assets", "audio")
RATE = 44100


def write_stereo_wav(path, left, right):
    n = min(len(left), len(right))
    peak = max(max((abs(x) for x in left[:n]), default=0.0), max((abs(x) for x in right[:n]), default=0.0), 1e-6)
    gain = 0.88 / peak if peak > 0.88 else 1.0
    frames = bytearray(n * 4)
    for i in range(n):
        lv = max(-1.0, min(1.0, left[i] * gain))
        rv = max(-1.0, min(1.0, right[i] * gain))
        struct.pack_into("<hh", frames, i * 4, int(lv * 32767.0), int(rv * 32767.0))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(RATE)
        wf.writeframes(frames)
    h = hashlib.sha256(open(path, "rb").read()).hexdigest()
    print(f"WROTE {os.path.basename(path)} ({os.path.getsize(path)} B) SHA256={h}")


def midi_hz(m):
    return 440.0 * (2.0 ** ((m - 69.0) / 12.0))


def build_bgm_pair(stem, bpm, beats, scale_notes, bass_seq, arp_seq, lead_seq, style):
    beat_sec = 60.0 / bpm
    dur = beats * beat_sec
    n = int(round(dur * RATE))
    p1_l, p1_r = [0.0] * n, [0.0] * n
    p2_l, p2_r = [0.0] * n, [0.0] * n
    rng = random.Random(hash(stem) & 0xFFFF)
    step_sec = beat_sec * 0.25  # 16th-note grid
    total_steps = beats * 4
    # Precompute tiny noise table for fast crisp hi-hat/snare/taiko transients
    ntab = [rng.uniform(-1.0, 1.0) for _ in range(4096)]

    for i in range(n):
        t = i / RATE
        step_f = t / step_sec
        step_i = int(step_f) % total_steps
        st = (step_f - math.floor(step_f)) * step_sec
        beat_f = t / beat_sec
        bt = (beat_f - math.floor(beat_f)) * beat_sec
        bar_i = (int(beat_f) // 4) % len(bass_seq)

        # Bass pulse (Phase I foundation)
        b_hz = midi_hz(bass_seq[bar_i])
        b_env = math.exp(-4.2 * bt) * 0.42 + 0.16
        bass = (math.sin(math.tau * b_hz * t) * 0.65 + math.sin(math.tau * b_hz * 2.0 * t) * 0.22) * b_env

        # Kick / Taiko drum on strong beats
        kick = 0.0
        if (step_i % 4 == 0) or (style == "crimson" and step_i % 8 in (0, 3, 6)):
            k_f = (112.0 if style == "crimson" else 98.0) * math.exp(-18.0 * st) + 38.0
            kick = math.sin(math.tau * k_f * st) * math.exp(-12.0 * st) * 0.52

        # Snare / Clapper on backbeats
        snare = 0.0
        if step_i % 8 == 4:
            snare = ntab[i & 4095] * math.exp(-22.0 * st) * 0.30 + math.sin(math.tau * 210.0 * st) * math.exp(-18.0 * st) * 0.16

        # Plucked Shamisen / Glacial Harp / Cosmic Bell ostinato (Phase I signature)
        arp_m = arp_seq[step_i % len(arp_seq)]
        a_hz = midi_hz(arp_m)
        if style == "crimson":
            # Crisp plucked shamisen string harmonic
            pluck = (math.sin(math.tau * a_hz * t) + 0.45 * math.sin(math.tau * a_hz * 2.0 * t) + 0.22 * math.sin(math.tau * a_hz * 3.0 * t)) * math.exp(-14.0 * st) * 0.26
        elif style == "storm":
            # Dramatic bowed epic string ostinato
            pluck = (math.sin(math.tau * a_hz * t) * 0.6 + math.sin(math.tau * a_hz * 2.0 * t) * 0.28) * min(1.0, st * 45.0) * math.exp(-5.5 * st) * 0.24
        else:
            # Cosmic FM bell / glass harmonic
            pluck = math.sin(math.tau * a_hz * t + 1.4 * math.sin(math.tau * a_hz * 2.41 * t)) * math.exp(-7.8 * st) * 0.25

        # Subtle atmospheric pad chord
        p_hz1 = midi_hz(scale_notes[bar_i % len(scale_notes)])
        p_hz2 = midi_hz(scale_notes[(bar_i + 2) % len(scale_notes)])
        pad = (math.sin(math.tau * p_hz1 * t) + math.sin(math.tau * p_hz2 * t)) * 0.11

        pan_a = 0.28 * math.sin(math.tau * t / (beat_sec * 4.0))
        sig1_l = bass + kick + snare + pluck * (1.0 - pan_a) + pad
        sig1_r = bass + kick + snare + pluck * (1.0 + pan_a) + pad

        # Phase II Overdrive Layer (exact sample-aligned synchronous stem!)
        lead_m = lead_seq[(step_i // 2) % len(lead_seq)]
        l_hz = midi_hz(lead_m)
        l_t = (t % (step_sec * 2.0))
        raw_lead = math.sin(math.tau * l_hz * t) + 0.55 * math.sin(math.tau * l_hz * 2.0 * t) + 0.30 * math.sin(math.tau * l_hz * 3.0 * t)
        if style == "crimson":
            # Screaming overdrive guitar/shamisen lead + rapid double-kick
            lead = math.tanh(raw_lead * 2.1) * math.exp(-3.4 * l_t) * 0.34
        elif style == "storm":
            # Soaring heroic brass horn octave lead + rolling thunder hi-hats
            lead = math.tanh((raw_lead + 0.45 * math.sin(math.tau * l_hz * 0.5 * t)) * 1.65) * min(1.0, l_t * 32.0) * math.exp(-2.2 * l_t) * 0.32
        else:
            # Piercing cosmic choir / synth arp lead + industrial pulse
            lead = math.tanh(math.sin(math.tau * l_hz * t + 1.1 * math.sin(math.tau * l_hz * 1.5 * t)) * 1.9) * math.exp(-2.8 * l_t) * 0.32
        hat = ntab[(i * 3) & 4095] * math.exp(-42.0 * st) * (0.14 if step_i % 2 == 1 else 0.08)
        sub_p2 = math.sin(math.tau * b_hz * 0.5 * t) * math.exp(-6.5 * st) * (0.28 if step_i % 2 == 0 else 0.0)
        sig2_l = lead * 1.08 + hat * 0.85 + sub_p2
        sig2_r = lead * 0.92 + hat * 1.15 + sub_p2

        # Smooth 8ms loop boundary cross-guard (zero click on seamless loop!)
        edge = 1.0
        if i < 256:
            edge = i / 256.0
        elif i > n - 256:
            edge = (n - i) / 256.0
        p1_l[i] = math.tanh(sig1_l * 0.95) * edge
        p1_r[i] = math.tanh(sig1_r * 0.95) * edge
        p2_l[i] = math.tanh(sig2_l * 1.05) * edge
        p2_r[i] = math.tanh(sig2_r * 1.05) * edge

    write_stereo_wav(os.path.join(AUDIO_DIR, f"bgm_{stem}.wav"), p1_l, p1_r)
    write_stereo_wav(os.path.join(AUDIO_DIR, f"bgm_{stem}_p2.wav"), p2_l, p2_r)


def make_sfx_pack():
    # 1. matrix_slow.wav — Witch-Time deep time-dilation dive + shimmering glass tail
    dur = 0.72
    n = int(RATE * dur)
    L, R = [0.0] * n, [0.0] * n
    for i in range(n):
        t = i / RATE
        u = t / dur
        f_dive = 420.0 * math.exp(-5.4 * t) + 46.0
        dive = math.sin(math.tau * f_dive * t) * math.exp(-2.6 * t) * 0.62
        glass = (math.sin(math.tau * (1760.0 - 480.0 * u) * t) * 0.22 + math.sin(math.tau * (2637.0 - 720.0 * u) * t) * 0.14) * math.exp(-4.2 * t)
        env = min(1.0, t * 280.0) * (1.0 - max(0.0, (u - 0.82) / 0.18))
        L[i] = (dive + glass * 1.1) * env
        R[i] = (dive + glass * 0.9) * env
    write_stereo_wav(os.path.join(AUDIO_DIR, "matrix_slow.wav"), L, R)

    # 2. team_burst.wav — 3-VRM synchronized heroic fanfare chord + triple blade whoosh
    dur = 0.85
    n = int(RATE * dur)
    rng = random.Random(502)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        u = t / dur
        wh = rng.uniform(-1.0, 1.0)
        lp = lp * 0.80 + wh * 0.20
        chord = (
            math.sin(math.tau * 293.66 * t) * 0.25
            + math.sin(math.tau * 440.0 * t) * 0.22
            + math.sin(math.tau * 587.33 * t) * 0.20
            + math.sin(math.tau * 880.0 * t) * 0.15
        ) * math.exp(-3.4 * t)
        sub = math.sin(math.tau * (130.0 * math.exp(-5.5 * t) + 42.0) * t) * math.exp(-3.1 * t) * 0.55
        slashes = 0.0
        for st_t in (0.0, 0.10, 0.20):
            if t >= st_t:
                dt = t - st_t
                slashes += (math.sin(math.tau * (2200.0 - 1100.0 * min(1.0, dt * 7.0)) * dt) * 0.26 + lp * 0.45) * math.exp(-15.0 * dt)
        env = min(1.0, t * 450.0) * (1.0 - max(0.0, (u - 0.85) / 0.15))
        L[i] = math.tanh((chord + sub + slashes * 1.08) * env * 1.2)
        R[i] = math.tanh((chord + sub + slashes * 0.92) * env * 1.2)
    write_stereo_wav(os.path.join(AUDIO_DIR, "team_burst.wav"), L, R)

    # 3. core_break.wav — Boss crystalline core shatter + booming stagger drop
    dur = 0.78
    n = int(RATE * dur)
    rng = random.Random(503)
    L, R = [0.0] * n, [0.0] * n
    for i in range(n):
        t = i / RATE
        u = t / dur
        sub = math.sin(math.tau * (165.0 * math.exp(-6.5 * t) + 36.0) * t) * math.exp(-3.6 * t) * 0.68
        shards = 0.0
        for k, fk in enumerate((2480.0, 3520.0, 4760.0, 6240.0)):
            if t >= k * 0.022:
                dt = t - k * 0.022
                shards += math.sin(math.tau * fk * dt) * math.exp(-12.5 * dt) * 0.18
        crack = rng.uniform(-1.0, 1.0) * math.exp(-26.0 * t) * 0.45
        env = min(1.0, t * 600.0) * (1.0 - max(0.0, (u - 0.84) / 0.16))
        L[i] = math.tanh((sub + shards * 1.12 + crack) * env * 1.25)
        R[i] = math.tanh((sub + shards * 0.88 + crack) * env * 1.25)
    write_stereo_wav(os.path.join(AUDIO_DIR, "core_break.wav"), L, R)

    # 4. relic_equip.wav — Clean ancient eclipse relic crystalline chime
    dur = 0.46
    n = int(RATE * dur)
    L, R = [0.0] * n, [0.0] * n
    for i in range(n):
        t = i / RATE
        u = t / dur
        c1 = math.sin(math.tau * 783.99 * t) * math.exp(-8.5 * t) * 0.38
        c2 = (math.sin(math.tau * 1174.66 * max(0.0, t - 0.055)) * math.exp(-7.5 * max(0.0, t - 0.055)) * 0.34) if t >= 0.055 else 0.0
        c3 = (math.sin(math.tau * 1567.98 * max(0.0, t - 0.11)) * math.exp(-6.8 * max(0.0, t - 0.11)) * 0.28) if t >= 0.11 else 0.0
        env = min(1.0, t * 400.0) * (1.0 - max(0.0, (u - 0.82) / 0.18))
        L[i] = (c1 + c2 * 0.9 + c3 * 1.1) * env
        R[i] = (c1 + c2 * 1.1 + c3 * 0.9) * env
    write_stereo_wav(os.path.join(AUDIO_DIR, "relic_equip.wav"), L, R)


if __name__ == "__main__":
    # 1. Crimson Shamisen-Rock (E Hirajoshi: E F# G B C)
    build_bgm_pair(
        "crimson", 136.0, 32,
        scale_notes=[64, 66, 67, 71, 72],
        bass_seq=[40, 40, 36, 38, 40, 43, 36, 35],
        arp_seq=[64, 71, 72, 71, 67, 66, 64, 71, 76, 72, 71, 67, 66, 64, 59, 64],
        lead_seq=[76, 76, 79, 78, 76, 72, 71, 72, 76, 79, 83, 84, 83, 79, 78, 76],
        style="crimson",
    )
    # 2. Epic Blizzard Storm (D Dorian/Minor: D E F G A Bb C)
    build_bgm_pair(
        "storm", 128.0, 32,
        scale_notes=[62, 65, 69, 70, 72],
        bass_seq=[38, 38, 34, 36, 38, 41, 34, 33],
        arp_seq=[62, 69, 65, 69, 70, 69, 65, 62, 60, 67, 64, 67, 69, 65, 64, 62],
        lead_seq=[74, 74, 77, 81, 79, 77, 74, 72, 70, 74, 77, 79, 81, 86, 84, 81],
        style="storm",
    )
    # 3. Cosmic Void Ophanim (C Phrygian/Harmonic Minor: C Db E F G Ab B)
    build_bgm_pair(
        "void", 120.0, 32,
        scale_notes=[60, 61, 67, 68, 71],
        bass_seq=[36, 36, 37, 36, 32, 31, 37, 35],
        arp_seq=[60, 67, 68, 71, 72, 68, 67, 61, 60, 64, 67, 72, 73, 72, 68, 67],
        lead_seq=[72, 73, 72, 68, 67, 71, 72, 75, 79, 80, 79, 75, 73, 72, 71, 67],
        style="void",
    )
    make_sfx_pack()
    print("WAVE5A_AUDIO_DONE")
