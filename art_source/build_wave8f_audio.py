"""
Wave-8F-1 — Heavy-Impact Layered Combat & Elemental SFX Upgrade (48 kHz, 16-bit PCM WAV)
Upgrades 14 core combat/elemental SFX in custom_assets/audio/ with:
  - Exponential pitch-dropped sub-bass punch (42–88 Hz) for physical weight
  - Crisp steel transient crack + harmonic blade ring-out
  - Short sculpted arena-tail decay + soft tanh limiting (peak <= 0.94, 0 NaN)
100% original procedural synthesis (CC0 / Project Original).
"""
import hashlib
import math
import os
import wave
import numpy as np

SR = 48000
OUT_DIR = r"d:\GITHUB\EclipseAscension\custom_assets\audio"


def _rng(seed):
    return np.random.default_rng(seed)


def _sub_punch(t, f0=115.0, f1=40.0, decay=11.0, k=18.0):
    freq = f1 + (f0 - f1) * np.exp(-k * t)
    phase = 2.0 * np.pi * np.cumsum(freq) / SR
    return np.sin(phase) * np.exp(-decay * t)


def _noise_bp(n, seed, lo_win=4, hi_win=38):
    x = _rng(seed).standard_normal(n)
    if lo_win > 1:
        k_lo = np.ones(lo_win) / lo_win
        x = np.convolve(x, k_lo, mode="same")
    if hi_win > 1:
        k_hi = np.ones(hi_win) / hi_win
        x = x - np.convolve(x, k_hi, mode="same")
    m = np.max(np.abs(x)) + 1e-8
    return x / m


def _metal_ring(t, freqs, decay=6.5):
    y = np.zeros_like(t)
    for i, f in enumerate(freqs):
        y += (1.0 / (1.0 + 0.55 * i)) * np.sin(2.0 * np.pi * f * t + 0.37 * i) * np.exp(-(decay + i * 1.4) * t)
    return y / (np.max(np.abs(y)) + 1e-8)


def _reverb_tail(x, taps=((0.029, 0.30), (0.053, 0.22), (0.087, 0.15), (0.131, 0.10))):
    y = x.copy()
    for d_s, g in taps:
        d = int(d_s * SR)
        if d < len(x):
            y[d:] += g * x[:-d]
    return y


def _finish(x, target_peak=0.92):
    x = np.nan_to_num(x, nan=0.0, posinf=0.0, neginf=0.0)
    # Soft tanh saturation for warm heavy punch without harsh clipping
    x = np.tanh(x * 1.35)
    # Smooth 4ms fade-out tail to eliminate clicks
    fade_n = min(len(x), int(0.004 * SR))
    if fade_n > 0:
        x[-fade_n:] *= np.linspace(1.0, 0.0, fade_n)
    m = float(np.max(np.abs(x))) + 1e-9
    return (x / m) * target_peak


def _save_wav(name, x):
    x = _finish(x, 0.92)
    pcm = np.clip(x * 32767.0, -32767, 32767).astype(np.int16)
    p = os.path.join(OUT_DIR, name)
    with wave.open(p, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    h = hashlib.sha256(open(p, "rb").read()).hexdigest()
    pk = float(np.max(np.abs(x)))
    assert np.isfinite(x).all() and pk <= 0.95, f"BAD AUDIO {name}: peak={pk}"
    print(f"WAV {name:22s} {os.path.getsize(p):7d} B  peak={pk:.3f}  sha256={h[:16]}")


def _t(dur):
    return np.linspace(0.0, dur, int(dur * SR), endpoint=False)


def build_all():
    os.makedirs(OUT_DIR, exist_ok=True)

    # 1. sword_light.wav — Crisp steel whip + subtle weight thump
    t = _t(0.28)
    whoosh = _noise_bp(len(t), 101, 2, 22) * (t / 0.04).clip(0, 1) * np.exp(-15.0 * t)
    edge = _metal_ring(t, [2140, 3420, 4880], decay=16.0) * np.exp(-8.0 * t)
    body = _sub_punch(t, 130, 52, decay=18.0, k=24.0)
    _save_wav("sword_light.wav", 0.58 * whoosh + 0.34 * edge + 0.42 * body)

    # 2. sword_heavy.wav — Deep cleave air tear + heavy iron bell + sub punch
    t = _t(0.46)
    whoosh = _noise_bp(len(t), 102, 5, 48) * np.exp(-9.2 * t)
    edge = _metal_ring(t, [920, 1780, 2960, 4420], decay=8.5)
    body = _sub_punch(t, 125, 38, decay=8.5, k=16.0)
    _save_wav("sword_heavy.wav", _reverb_tail(0.48 * whoosh + 0.42 * edge + 0.72 * body))

    # 3. sword_twin.wav — Double-edge quick scissor slice
    t = _t(0.34)
    w1 = _noise_bp(len(t), 103, 2, 18) * np.exp(-18.0 * t)
    s2 = np.roll(w1, int(0.075 * SR))
    s2[: int(0.075 * SR)] = 0.0
    ring = _metal_ring(t, [2420, 3880, 5120], decay=13.0)
    body = _sub_punch(t, 145, 58, decay=16.0)
    _save_wav("sword_twin.wav", 0.52 * w1 + 0.48 * s2 + 0.38 * ring + 0.32 * body)

    # 4. finisher_cut.wav — Razor iaijutsu tear + icy steel sustain
    t = _t(0.72)
    silence_pad = np.exp(-((t - 0.06) / 0.035) ** 2)
    crack = _noise_bp(len(t), 104, 1, 14) * silence_pad * 1.4
    ring = _metal_ring(t, [1420, 2680, 4120, 5940], decay=4.6) * np.clip((t - 0.04) / 0.02, 0, 1)
    sub = _sub_punch(t, 160, 34, decay=5.2, k=14.0)
    _save_wav("finisher_cut.wav", _reverb_tail(0.60 * crack + 0.58 * ring + 0.78 * sub))

    # 5. finisher_impact.wav — Colossal seismic execution boom + brief pre-swell
    t = _t(0.95)
    swell = np.clip(t / 0.055, 0, 1)
    sub = _sub_punch(t, 138, 28, decay=3.6, k=11.0) * swell
    blast = _noise_bp(len(t), 105, 8, 90) * np.exp(-4.8 * t) * swell
    gong = _metal_ring(t, [310, 622, 1180, 2240], decay=3.2) * swell
    _save_wav("finisher_impact.wav", _reverb_tail(0.92 * sub + 0.65 * blast + 0.42 * gong))

    # 6. phase2_shatter.wav — Glassy seal break + deep war-horn drop
    t = _t(0.88)
    shards = _metal_ring(t, [2640, 3910, 5240, 6780], decay=7.2) + 0.55 * _noise_bp(len(t), 106, 1, 10) * np.exp(-6.2 * t)
    drop = _sub_punch(t, 180, 32, decay=3.8, k=10.5)
    horn = (np.sin(2 * np.pi * 110 * t) + 0.5 * np.sin(2 * np.pi * 165 * t)) * np.exp(-2.8 * t)
    _save_wav("phase2_shatter.wav", _reverb_tail(0.55 * shards + 0.78 * drop + 0.32 * horn))

    # 7. core_break.wav — Crisp armor shatter + triumphant sub pop
    t = _t(0.62)
    crisp = _noise_bp(len(t), 107, 1, 16) * np.exp(-10.0 * t)
    chime = _metal_ring(t, [1180, 1770, 2940, 4410], decay=5.8)
    sub = _sub_punch(t, 142, 42, decay=6.8, k=17.0)
    _save_wav("core_break.wav", _reverb_tail(0.58 * crisp + 0.52 * chime + 0.72 * sub))

    # 8. ult_slash.wav — Huge anime ultimate dimensional tear
    t = _t(0.84)
    tear = _noise_bp(len(t), 108, 3, 28) * np.exp(-6.0 * t)
    ring = _metal_ring(t, [1040, 2120, 3680, 5340], decay=4.2)
    sub = _sub_punch(t, 170, 30, decay=4.2, k=12.0)
    _save_wav("ult_slash.wav", _reverb_tail(0.62 * tear + 0.54 * ring + 0.88 * sub))

    # 9. elem_fire.wav — Roaring low flame burst + crackle
    t = _t(0.68)
    roar = _noise_bp(len(t), 109, 10, 95) * (t / 0.04).clip(0, 1) * np.exp(-4.6 * t)
    crackle = _noise_bp(len(t), 110, 1, 8) * (_rng(111).random(len(t)) > 0.96).astype(float) * np.exp(-5.0 * t)
    sub = _sub_punch(t, 96, 34, decay=5.6, k=12.0)
    _save_wav("elem_fire.wav", _reverb_tail(0.75 * roar + 0.42 * crackle + 0.68 * sub))

    # 10. elem_ice.wav — Crystalline glacier fracture + sharp high ping
    t = _t(0.62)
    cryst = _metal_ring(t, [2960, 4440, 6120, 7480], decay=6.0)
    crack = _noise_bp(len(t), 112, 1, 10) * np.exp(-12.0 * t)
    sub = _sub_punch(t, 118, 44, decay=7.5, k=18.0)
    _save_wav("elem_ice.wav", _reverb_tail(0.64 * cryst + 0.48 * crack + 0.45 * sub))

    # 11. elem_lightning.wav — Sharp plasma snap + rolling thunder sub
    t = _t(0.68)
    snap = _noise_bp(len(t), 113, 1, 6) * np.exp(-20.0 * t) * 1.4
    zap = np.sign(np.sin(2 * np.pi * (880 * np.exp(-6.0 * t) + 120) * t)) * np.exp(-11.0 * t) * 0.28
    thunder = _noise_bp(len(t), 114, 14, 120) * np.exp(-3.4 * t) + 0.7 * _sub_punch(t, 110, 32, decay=4.0)
    _save_wav("elem_lightning.wav", _reverb_tail(0.72 * snap + zap + 0.76 * thunder))

    # 12. elem_void.wav — Deep inverted bass warp + glassy resonance
    t = _t(0.72)
    wob = np.sin(2 * np.pi * (68 + 26 * np.sin(2 * np.pi * 6.5 * t)) * t) * np.exp(-3.8 * t)
    glass = _metal_ring(t, [740, 1480, 2960], decay=4.8)
    sub = _sub_punch(t, 150, 28, decay=4.0, k=10.0)
    _save_wav("elem_void.wav", _reverb_tail(0.56 * wob + 0.42 * glass + 0.72 * sub))

    # 13. elem_earth.wav — Heavy tectonic boulder thud + gravel rumble
    t = _t(0.74)
    rumble = _noise_bp(len(t), 115, 16, 130) * np.exp(-4.2 * t)
    thud = _sub_punch(t, 92, 26, decay=4.4, k=11.0)
    gravel = _noise_bp(len(t), 116, 2, 20) * np.exp(-8.5 * t) * 0.45
    _save_wav("elem_earth.wav", _reverb_tail(0.88 * thud + 0.68 * rumble + gravel))

    # 14. elem_wind.wav — High-velocity emerald razor gust
    t = _t(0.56)
    env = np.sin(np.pi * (t / 0.56).clip(0, 1)) ** 0.7 * np.exp(-2.8 * t)
    gust = _noise_bp(len(t), 117, 3, 28) * env
    whistle = _metal_ring(t, [1680, 2520], decay=7.0) * env * 0.28
    sub = _sub_punch(t, 112, 48, decay=9.0)
    _save_wav("elem_wind.wav", _reverb_tail(0.78 * gust + whistle + 0.36 * sub))


if __name__ == "__main__":
    build_all()
    print("WAVE_8F1_AUDIO_DONE")
