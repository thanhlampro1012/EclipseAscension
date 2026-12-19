"""
Wave-4A / 4B Original High-Impact Combat & Cinematic Foley Audio Builder
Generates crisp 44.1 kHz 16-bit Stereo PCM WAV files directly into custom_assets/audio/:
  - ult_charge.wav     : Cinematic resonance swell + crystal harmonic + sub-bass riser
  - ult_slash.wav      : Dimensional glass-shatter slash + layered steel ring + bass drop
  - phase2_shatter.wav : Tectonic arena floor rupture + volcanic rumble + crystal crackle
  - finisher_cut.wav   : Execution cross-slash razor steel ring + anime whoosh tail
  - voice_hero.wav     : Sharp combat focus chime + steel draw energy (replaces soft synth)

100% original procedural synthesis (no external paid assets, deterministic seed).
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
    gain = 0.90 / peak if peak > 0.90 else 1.0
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


def make_ult_charge():
    dur = 0.78
    n = int(RATE * dur)
    rng = random.Random(401)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        u = t / dur
        # Rising sub-bass + crystalline harmonics + sweeping wind rush
        f_sub = 55.0 + 95.0 * (u ** 2.2)
        sub = math.sin(2.0 * math.pi * f_sub * t) * 0.45 * (u ** 0.7)
        bell_f = 587.33 * (1.0 + 0.12 * u)
        bell = (
            math.sin(2.0 * math.pi * bell_f * t) * 0.24
            + math.sin(2.0 * math.pi * bell_f * 1.5 * t) * 0.16
            + math.sin(2.0 * math.pi * bell_f * 2.98 * t) * 0.11
        ) * math.exp(-2.8 * abs(u - 0.65))
        wh = rng.uniform(-1.0, 1.0)
        lp = lp * (0.94 - 0.42 * u) + wh * (0.06 + 0.42 * u)
        shimmer = math.sin(2.0 * math.pi * (1420.0 + 1800.0 * u) * t) * 0.10 * u
        env = min(1.0, t * 18.0) * (1.0 - max(0.0, (u - 0.90) / 0.10))
        pan = 0.22 * math.sin(u * math.pi * 3.0)
        sig = (sub + bell + lp * 0.55 * u + shimmer) * env
        L[i] = sig * (1.0 - pan)
        R[i] = sig * (1.0 + pan)
    write_stereo_wav(os.path.join(AUDIO_DIR, "ult_charge.wav"), L, R)


def make_ult_slash():
    dur = 0.88
    n = int(RATE * dur)
    rng = random.Random(402)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    hp = 0.0
    prev = 0.0
    for i in range(n):
        t = i / RATE
        u = t / dur
        # Instant bass drop + razor metallic slash + dimensional glass shatter shards
        f_drop = 155.0 * math.exp(-5.8 * t) + 34.0
        sub = math.sin(2.0 * math.pi * f_drop * t) * math.exp(-2.9 * t) * 0.68
        steel_f = 1980.0 - 920.0 * min(1.0, t * 4.5)
        steel = (
            math.sin(2.0 * math.pi * steel_f * t + 1.8 * math.sin(2.0 * math.pi * 640.0 * t)) * 0.34
            + math.sin(2.0 * math.pi * steel_f * 1.62 * t) * 0.20
        ) * math.exp(-7.5 * t)
        # Glass shatter high sparkles after 0.06s
        shard = 0.0
        if t > 0.05:
            st = t - 0.05
            for k, fk in enumerate((3120.0, 4480.0, 5690.0, 7120.0)):
                burst = math.exp(-14.0 * max(0.0, st - k * 0.028)) if st >= k * 0.028 else 0.0
                shard += math.sin(2.0 * math.pi * fk * st) * burst * 0.14
        wh = rng.uniform(-1.0, 1.0)
        lp = lp * 0.82 + wh * 0.18
        hp = wh - prev
        prev = wh
        air = (lp * 0.42 * math.exp(-5.2 * t) + hp * 0.28 * math.exp(-16.0 * t))
        env = min(1.0, t * 600.0) * (1.0 - max(0.0, (u - 0.86) / 0.14))
        s_l = (sub + steel * 1.05 + shard * 0.90 + air) * env
        s_r = (sub + steel * 0.92 + shard * 1.12 + air * 0.96) * env
        L[i] = math.tanh(s_l * 1.35)
        R[i] = math.tanh(s_r * 1.35)
    write_stereo_wav(os.path.join(AUDIO_DIR, "ult_slash.wav"), L, R)


def make_phase2_shatter():
    dur = 1.18
    n = int(RATE * dur)
    rng = random.Random(403)
    L, R = [0.0] * n, [0.0] * n
    lp1, lp2 = 0.0, 0.0
    for i in range(n):
        t = i / RATE
        u = t / dur
        # Deep seismic floor crack + magma surge + falling obsidian shards
        wh = rng.uniform(-1.0, 1.0)
        lp1 = lp1 * 0.965 + wh * 0.035
        lp2 = lp2 * 0.74 + wh * 0.26
        rumble = (math.sin(2.0 * math.pi * (46.0 - 16.0 * u) * t) * 0.58 + lp1 * 2.4) * math.exp(-1.8 * t)
        crack = 0.0
        for ct, amp in ((0.0, 0.95), (0.11, 0.72), (0.24, 0.64), (0.41, 0.50)):
            if t >= ct:
                dt = t - ct
                crack += lp2 * math.exp(-26.0 * dt) * amp
                crack += math.sin(2.0 * math.pi * (240.0 + 380.0 * math.exp(-18.0 * dt)) * dt) * math.exp(-14.0 * dt) * amp * 0.35
        # Crystalline void chime overtone
        crystal = math.sin(2.0 * math.pi * 1175.0 * t + 0.9 * math.sin(2.0 * math.pi * 210.0 * t)) * math.exp(-3.4 * t) * 0.16
        env = min(1.0, t * 420.0) * (1.0 - max(0.0, (u - 0.84) / 0.16))
        L[i] = math.tanh((rumble + crack * 1.04 + crystal * 0.85) * env * 1.25)
        R[i] = math.tanh((rumble + crack * 0.94 + crystal * 1.15) * env * 1.25)
    write_stereo_wav(os.path.join(AUDIO_DIR, "phase2_shatter.wav"), L, R)


def make_finisher_cut():
    dur = 0.76
    n = int(RATE * dur)
    rng = random.Random(404)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        u = t / dur
        # Twin razor katana X-slash + dramatic anime silence-gap + sub bloom
        wh = rng.uniform(-1.0, 1.0)
        lp = lp * 0.78 + wh * 0.22
        cut1 = (math.sin(2.0 * math.pi * (2450.0 - 1200.0 * min(1.0, t * 6.0)) * t) * 0.36 + lp * 0.55) * math.exp(-18.0 * t)
        cut2 = 0.0
        if t >= 0.13:
            dt = t - 0.13
            cut2 = (math.sin(2.0 * math.pi * (2860.0 - 1350.0 * min(1.0, dt * 6.0)) * dt) * 0.42 + lp * 0.62) * math.exp(-14.0 * dt)
        bloom = 0.0
        if t >= 0.22:
            dt2 = t - 0.22
            bloom = math.sin(2.0 * math.pi * (92.0 * math.exp(-3.5 * dt2) + 38.0) * dt2) * math.exp(-3.6 * dt2) * 0.62
        ring = math.sin(2.0 * math.pi * 1568.0 * t) * math.exp(-5.2 * t) * 0.14
        env = min(1.0, t * 700.0) * (1.0 - max(0.0, (u - 0.85) / 0.15))
        L[i] = math.tanh((cut1 * 1.15 + cut2 * 0.85 + bloom + ring) * env * 1.3)
        R[i] = math.tanh((cut1 * 0.85 + cut2 * 1.15 + bloom + ring) * env * 1.3)
    write_stereo_wav(os.path.join(AUDIO_DIR, "finisher_cut.wav"), L, R)


def make_voice_hero():
    dur = 0.44
    n = int(RATE * dur)
    rng = random.Random(405)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        u = t / dur
        # Crisp anime steel-resonance kiai aura (clean & badass, zero cartoonish beep!)
        wh = rng.uniform(-1.0, 1.0)
        lp = lp * 0.85 + wh * 0.15
        f0 = 330.0 + 180.0 * math.exp(-9.0 * t)
        tone = (
            math.sin(2.0 * math.pi * f0 * t) * 0.22
            + math.sin(2.0 * math.pi * f0 * 2.0 * t) * 0.18
            + math.sin(2.0 * math.pi * f0 * 3.01 * t) * 0.12
        ) * math.exp(-6.5 * t)
        breath = lp * 0.48 * math.sin(min(1.0, u * 1.4) * math.pi) * math.exp(-4.5 * t)
        shing = math.sin(2.0 * math.pi * 2640.0 * t) * math.exp(-15.0 * t) * 0.18
        env = min(1.0, t * 280.0) * (1.0 - max(0.0, (u - 0.82) / 0.18))
        s = (tone + breath + shing) * env
        L[i] = s * 0.96
        R[i] = s * 1.04
    write_stereo_wav(os.path.join(AUDIO_DIR, "voice_hero.wav"), L, R)


if __name__ == "__main__":
    make_ult_charge()
    make_ult_slash()
    make_phase2_shatter()
    make_finisher_cut()
    make_voice_hero()
    print("WAVE4A_AUDIO_DONE")
