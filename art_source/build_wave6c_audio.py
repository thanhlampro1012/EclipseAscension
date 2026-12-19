"""
Wave-6C — Studio-Layered 44.1 kHz 16-bit Stereo Combat & Elemental SFX Suite
Synthesizes 18 crisp, punchy, distinct WAVs directly into custom_assets/audio/:
  - 9 Elemental Skill Banks: elem_fire, elem_ice, elem_lightning, elem_water, elem_wind,
                             elem_earth, elem_light, elem_void, elem_nature
  - 4 Weapon-Family Foley:   sword_twin, weapon_greatsword, weapon_pole, weapon_chakram
  - 4 Boss Roars/Voices:     roar_dragon, screech_spider, drone_eldritch, voice_boss
  - 1 Victory Finisher:      finisher_impact

100% original procedural DSP synthesis (deterministic seed, zero paid assets).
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


def write_wav(name, left, right):
    path = os.path.join(AUDIO_DIR, name)
    n = min(len(left), len(right))
    peak = max(max((abs(x) for x in left[:n]), default=0.0), max((abs(x) for x in right[:n]), default=0.0), 1e-6)
    gain = 0.90 / peak if peak > 0.01 else 1.0
    frames = bytearray(n * 4)
    for i in range(n):
        lv = max(-1.0, min(1.0, math.tanh(left[i] * gain * 1.15)))
        rv = max(-1.0, min(1.0, math.tanh(right[i] * gain * 1.15)))
        struct.pack_into("<hh", frames, i * 4, int(lv * 32767.0), int(rv * 32767.0))
    os.makedirs(AUDIO_DIR, exist_ok=True)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(RATE)
        wf.writeframes(frames)
    h = hashlib.sha256(open(path, "rb").read()).hexdigest()
    print(f"WROTE {name} ({os.path.getsize(path)} B) SHA256={h}")


def sub_drop(f0, f1, k, dec, t):
    ph = math.tau * (f1 * t + (f0 - f1) * (1.0 - math.exp(-k * t)) / k)
    return math.sin(ph) * math.exp(-dec * t)


def make_noise(seed, n):
    rng = random.Random(seed)
    return [rng.uniform(-1.0, 1.0) for _ in range(n)]


def synth_elements():
    # 1. elem_fire.wav — Roaring blaze pillar + crackling embers + deep ignition sub
    n = int(RATE * 0.78)
    ns = make_noise(601, n)
    L, R = [0.0] * n, [0.0] * n
    lp_l = lp_r = hp_l = 0.0
    for i in range(n):
        t = i / RATE
        x_n = ns[i]
        lp_l += (x_n - lp_l) * (0.06 + 0.14 * math.exp(-5.0 * t))
        lp_r += (ns[(i + 97) % n] - lp_r) * (0.06 + 0.14 * math.exp(-5.0 * t))
        hp_l = x_n - lp_l
        crackle = hp_l * (1.0 if abs(ns[(i * 7) % n]) > 0.92 else 0.08) * math.exp(-3.6 * t) * 0.72
        roar_env = min(1.0, t * 28.0) * math.exp(-3.2 * t)
        sub = sub_drop(142.0, 36.0, 16.0, 5.2, t) * 0.92
        L[i] = sub + lp_l * roar_env * 1.45 + crackle * 1.1
        R[i] = sub + lp_r * roar_env * 1.45 + crackle * 0.9
    write_wav("elem_fire.wav", L, R)

    # 2. elem_ice.wav — Crystalline glacier shatter + high inharmonic chimes + crisp frost snap
    n = int(RATE * 0.74)
    ns = make_noise(602, n)
    L, R = [0.0] * n, [0.0] * n
    freqs_l = [1860.0, 2790.0, 3910.0, 5240.0, 6820.0]
    freqs_r = [1915.0, 2840.0, 4040.0, 5390.0, 6950.0]
    for i in range(n):
        t = i / RATE
        sh_l = sum(math.sin(math.tau * f * t + 0.6 * math.sin(math.tau * f * 1.41 * t)) * math.exp(-(7.0 + idx * 2.4) * t) for idx, f in enumerate(freqs_l)) * 0.28
        sh_r = sum(math.sin(math.tau * f * t + 0.6 * math.sin(math.tau * f * 1.37 * t)) * math.exp(-(7.0 + idx * 2.4) * t) for idx, f in enumerate(freqs_r)) * 0.28
        # Secondary shatter burst at t = 0.08s
        t2 = max(0.0, t - 0.08)
        sh2 = (math.sin(math.tau * 3320.0 * t2) + 0.7 * math.sin(math.tau * 4780.0 * t2)) * math.exp(-14.0 * t2) * (0.45 if t >= 0.08 else 0.0)
        snap = ns[i] * math.exp(-38.0 * t) * 0.62
        sub = sub_drop(165.0, 48.0, 28.0, 12.0, t) * 0.68
        L[i] = sub + sh_l + sh2 * 1.15 + snap
        R[i] = sub + sh_r + sh2 * 0.85 + snap
    write_wav("elem_ice.wav", L, R)

    # 3. elem_lightning.wav — Blinding thunderclap crack + electric plasma buzz + sky rumble
    n = int(RATE * 0.82)
    ns = make_noise(603, n)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        lp += (ns[i] - lp) * 0.045
        crack = ns[i] * math.exp(-44.0 * t) * 1.15
        zap_f = 240.0 + 1800.0 * abs(math.sin(math.tau * 22.0 * t))
        zap = math.tanh(math.sin(math.tau * zap_f * t) * 3.0) * math.exp(-8.5 * t) * 0.42
        thunder = (lp * 2.1 + sub_drop(118.0, 32.0, 12.0, 3.6, t) * 0.95) * min(1.0, t * 55.0) * math.exp(-2.8 * t)
        pan = 0.24 * math.sin(math.tau * 14.0 * t)
        L[i] = crack + zap * (1.0 - pan) + thunder
        R[i] = crack + zap * (1.0 + pan) + thunder * 0.96
    write_wav("elem_lightning.wav", L, R)

    # 4. elem_water.wav — Surging pressurized tidal vortex + bright splash spray + deep sub wave
    n = int(RATE * 0.76)
    ns = make_noise(604, n)
    L, R = [0.0] * n, [0.0] * n
    bp_l = bp_r = low_l = low_r = 0.0
    for i in range(n):
        t = i / RATE
        sweep = 0.05 + 0.26 * math.sin(min(math.pi, t * 5.2))
        bp_l += (ns[i] - bp_l) * sweep
        low_l += (bp_l - low_l) * 0.04
        bp_r += (ns[(i + 131) % n] - bp_r) * sweep
        low_r += (bp_r - low_r) * 0.04
        wave_env = min(1.0, t * 20.0) * math.exp(-3.4 * t)
        droplet = math.sin(math.tau * (980.0 + 620.0 * math.sin(t * 28.0)) * t) * math.exp(-11.0 * t) * 0.22
        sub = sub_drop(130.0, 44.0, 15.0, 5.6, t) * 0.80
        L[i] = sub + (bp_l - low_l) * wave_env * 2.2 + droplet * 1.15
        R[i] = sub + (bp_r - low_r) * wave_env * 2.2 + droplet * 0.85
    write_wav("elem_water.wav", L, R)

    # 5. elem_wind.wav — Twin razor gale blades whistling + supersonic pressure slice
    n = int(RATE * 0.62)
    ns = make_noise(605, n)
    L, R = [0.0] * n, [0.0] * n
    a_l = b_l = a_r = b_r = 0.0
    for i in range(n):
        t = i / RATE
        cut = 0.12 + 0.34 * math.exp(-8.0 * t)
        a_l += (ns[i] - a_l) * cut
        b_l += (a_l - b_l) * 0.06
        a_r += (ns[(i + 73) % n] - a_r) * cut
        b_r += (a_r - b_r) * 0.06
        whistle_f = 1340.0 * math.exp(-2.8 * t) + 460.0
        wh = math.sin(math.tau * whistle_f * t) * min(1.0, t * 35.0) * math.exp(-6.5 * t) * 0.38
        env = min(1.0, t * 48.0) * math.exp(-5.4 * t)
        L[i] = (a_l - b_l) * env * 2.4 + wh * 1.12 + sub_drop(155.0, 52.0, 26.0, 14.0, t) * 0.48
        R[i] = (a_r - b_r) * env * 2.4 + wh * 0.88 + sub_drop(155.0, 52.0, 26.0, 14.0, t) * 0.48
    write_wav("elem_wind.wav", L, R)

    # 6. elem_earth.wav — Tectonic monolith impact + sub earthquake + tumbling stone debris
    n = int(RATE * 0.84)
    ns = make_noise(606, n)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        lp += (ns[i] - lp) * 0.055
        slam = sub_drop(112.0, 28.0, 14.0, 3.8, t) * 1.15
        crunch = math.tanh((lp * 2.4 + slam * 0.8) * 2.0) * math.exp(-4.0 * t) * 0.82
        rubble = ns[i] * (0.42 if abs(ns[(i * 11) % n]) > 0.78 else 0.08) * math.exp(-3.0 * t)
        L[i] = slam * 0.55 + crunch + rubble * 1.1
        R[i] = slam * 0.55 + crunch + rubble * 0.9
    write_wav("elem_earth.wav", L, R)

    # 7. elem_light.wav — Radiant celestial fifth chord + piercing solar beam chime
    n = int(RATE * 0.80)
    ns = make_noise(607, n)
    L, R = [0.0] * n, [0.0] * n
    chord = [440.0, 659.25, 880.0, 1318.5, 1760.0]
    for i in range(n):
        t = i / RATE
        beam_l = sum(math.sin(math.tau * f * t + 0.35 * math.sin(math.tau * f * 2.0 * t)) * math.exp(-(3.2 + k * 0.8) * t) for k, f in enumerate(chord)) * 0.24
        beam_r = sum(math.sin(math.tau * (f * 1.004) * t + 0.35 * math.sin(math.tau * f * 2.0 * t)) * math.exp(-(3.2 + k * 0.8) * t) for k, f in enumerate(chord)) * 0.24
        sub = sub_drop(160.0, 55.0, 20.0, 7.5, t) * 0.65
        air = ns[i] * math.exp(-16.0 * t) * 0.28
        env = min(1.0, t * 80.0)
        L[i] = (sub + beam_l + air) * env
        R[i] = (sub + beam_r + air) * env
    write_wav("elem_light.wav", L, R)

    # 8. elem_void.wav — Gravitational bass implosion + dissonant dark-matter tear
    n = int(RATE * 0.85)
    ns = make_noise(608, n)
    L, R = [0.0] * n, [0.0] * n
    for i in range(n):
        t = i / RATE
        # Reverse-suction swell into bass tear at t=0.14s
        if t < 0.14:
            u = t / 0.14
            suck = math.sin(math.tau * (90.0 + 340.0 * u * u) * t) * (u * u) * 0.55
            L[i] = suck
            R[i] = suck
        else:
            td = t - 0.14
            sub = sub_drop(125.0, 26.0, 14.0, 3.8, td) * 1.15
            warp_l = math.sin(math.tau * 78.0 * td + 3.2 * math.sin(math.tau * 111.0 * td)) * math.exp(-4.4 * td) * 0.52
            warp_r = math.sin(math.tau * 82.0 * td + 3.2 * math.sin(math.tau * 117.0 * td)) * math.exp(-4.4 * td) * 0.52
            tear = ns[i] * math.exp(-12.0 * td) * 0.36
            L[i] = sub + warp_l + tear
            R[i] = sub + warp_r + tear
    write_wav("elem_void.wav", L, R)

    # 9. elem_nature.wav — Spirit blossom bell flourish + soft leaf-gust resonance
    n = int(RATE * 0.72)
    ns = make_noise(609, n)
    L, R = [0.0] * n, [0.0] * n
    pent = [523.25, 659.25, 783.99, 1046.5, 1318.5]
    a_n = 0.0
    for i in range(n):
        t = i / RATE
        a_n += (ns[i] - a_n) * 0.16
        bell_l = bell_r = 0.0
        for idx, f in enumerate(pent):
            ts = t - idx * 0.042
            if ts >= 0.0:
                s = math.sin(math.tau * f * ts + 0.8 * math.sin(math.tau * f * 2.75 * ts)) * math.exp(-8.5 * ts) * 0.24
                if idx % 2 == 0:
                    bell_l += s * 1.15
                    bell_r += s * 0.85
                else:
                    bell_l += s * 0.85
                    bell_r += s * 1.15
        gust = a_n * min(1.0, t * 24.0) * math.exp(-4.8 * t) * 0.72
        sub = sub_drop(140.0, 58.0, 22.0, 10.0, t) * 0.45
        L[i] = sub + bell_l + gust
        R[i] = sub + bell_r + gust
    write_wav("elem_nature.wav", L, R)


def synth_weapons():
    # 10. sword_twin.wav — Lightning-fast twin cross-slice double zip!
    n = int(RATE * 0.44)
    ns = make_noise(610, n)
    L, R = [0.0] * n, [0.0] * n
    a = 0.0
    for i in range(n):
        t = i / RATE
        a += (ns[i] - a) * 0.30
        s1 = (a * 1.6 + math.sin(math.tau * 2480.0 * t + 1.2 * math.sin(math.tau * 3790.0 * t)) * 0.48) * math.exp(-22.0 * t)
        t2 = t - 0.095
        s2 = ((a * 1.6 + math.sin(math.tau * 2840.0 * t2 + 1.2 * math.sin(math.tau * 4210.0 * t2)) * 0.48) * math.exp(-20.0 * t2)) if t2 >= 0.0 else 0.0
        L[i] = s1 * 1.15 + s2 * 0.78
        R[i] = s1 * 0.78 + s2 * 1.15
    write_wav("sword_twin.wav", L, R)

    # 11. weapon_greatsword.wav — Colossal heavy iron slab cleave + deep metallic anvil clang!
    n = int(RATE * 0.64)
    ns = make_noise(611, n)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        lp += (ns[i] - lp) * 0.14
        whoosh = lp * min(1.0, t * 28.0) * math.exp(-7.5 * t) * 1.9
        sub = sub_drop(138.0, 34.0, 18.0, 6.2, t) * 1.05
        anvil = (math.sin(math.tau * 620.0 * t + 1.8 * math.sin(math.tau * 985.0 * t)) + 0.55 * math.sin(math.tau * 1490.0 * t)) * math.exp(-8.8 * t) * 0.44
        L[i] = sub + whoosh + anvil * 1.08
        R[i] = sub + whoosh + anvil * 0.92
    write_wav("weapon_greatsword.wav", L, R)

    # 12. weapon_pole.wav — Whipping spear/scythe shaft crack + piercing lance tip zing
    n = int(RATE * 0.48)
    ns = make_noise(612, n)
    L, R = [0.0] * n, [0.0] * n
    a = b = 0.0
    for i in range(n):
        t = i / RATE
        a += (ns[i] - a) * 0.24
        b += (a - b) * 0.07
        whip = (a - b) * min(1.0, t * 50.0) * math.exp(-15.0 * t) * 2.5
        pierce_f = 1850.0 * math.exp(-4.5 * t) + 720.0
        zing = math.sin(math.tau * pierce_f * t + 0.9 * math.sin(math.tau * pierce_f * 1.62 * t)) * math.exp(-13.0 * t) * 0.46
        sub = sub_drop(170.0, 56.0, 34.0, 16.0, t) * 0.58
        L[i] = whip + zing * 1.1 + sub
        R[i] = whip + zing * 0.9 + sub
    write_wav("weapon_pole.wav", L, R)

    # 13. weapon_chakram.wav — Spinning resonant bronze/steel war-ring harmonic whirr + throw zing
    n = int(RATE * 0.52)
    ns = make_noise(613, n)
    L, R = [0.0] * n, [0.0] * n
    for i in range(n):
        t = i / RATE
        spin_mod = 0.65 + 0.35 * math.sin(math.tau * 24.0 * t)
        ring_l = (math.sin(math.tau * 1580.0 * t) + 0.6 * math.sin(math.tau * 2540.0 * t) + 0.35 * math.sin(math.tau * 3890.0 * t)) * spin_mod * math.exp(-7.2 * t) * 0.42
        ring_r = (math.sin(math.tau * 1610.0 * t) + 0.6 * math.sin(math.tau * 2590.0 * t) + 0.35 * math.sin(math.tau * 3940.0 * t)) * (1.3 - spin_mod) * math.exp(-7.2 * t) * 0.42
        air = ns[i] * spin_mod * math.exp(-12.0 * t) * 0.36
        L[i] = ring_l + air
        R[i] = ring_r + air
    write_wav("weapon_chakram.wav", L, R)


def synth_boss_roars_and_finisher():
    # 14. roar_dragon.wav — Sub-bass guttural dragon/beast roar + fierce breath rasp
    n = int(RATE * 1.15)
    ns = make_noise(614, n)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        lp += (ns[i] - lp) * 0.14
        f0 = 96.0 * math.exp(-1.1 * t) + 54.0 + 9.0 * math.sin(math.tau * 19.0 * t)
        growl = math.tanh((math.sin(math.tau * f0 * t) + 0.7 * math.sin(math.tau * f0 * 2.02 * t) + 0.45 * math.sin(math.tau * f0 * 3.14 * t) + lp * 1.2) * 2.4)
        env = min(1.0, t * 14.0) * math.exp(-2.1 * max(0.0, t - 0.18))
        sub = sub_drop(105.0, 32.0, 6.0, 2.4, t) * 0.75
        L[i] = (growl * 0.78 + sub) * env
        R[i] = (growl * 0.74 + sub + lp * 0.25) * env
    write_wav("roar_dragon.wav", L, R)

    # 15. screech_spider.wav — Predatory chittering insectoid shriek
    n = int(RATE * 0.85)
    ns = make_noise(615, n)
    L, R = [0.0] * n, [0.0] * n
    for i in range(n):
        t = i / RATE
        chitter = 0.5 + 0.5 * math.sin(math.tau * 34.0 * t)
        f_sh = 1420.0 + 780.0 * math.sin(math.tau * 3.5 * t) * math.exp(-1.6 * t)
        sh = math.tanh(math.sin(math.tau * f_sh * t + 2.4 * math.sin(math.tau * f_sh * 1.73 * t)) * 2.2) * chitter
        env = min(1.0, t * 22.0) * math.exp(-3.2 * t)
        L[i] = (sh * 0.72 + ns[i] * chitter * 0.35) * env
        R[i] = (sh * 0.68 + ns[(i + 61) % n] * chitter * 0.35) * env
    write_wav("screech_spider.wav", L, R)

    # 16. drone_eldritch.wav — Abyssal cosmic brass-choir tritone horror horn
    n = int(RATE * 1.25)
    ns = make_noise(616, n)
    L, R = [0.0] * n, [0.0] * n
    for i in range(n):
        t = i / RATE
        env = min(1.0, t * 8.0) * math.exp(-1.8 * max(0.0, t - 0.28))
        h1 = math.sin(math.tau * 55.0 * t + 1.8 * math.sin(math.tau * 77.78 * t))  # A1 + Eb2 tritone FM!
        h2 = math.sin(math.tau * 110.5 * t + 1.4 * math.sin(math.tau * 156.0 * t))
        h3 = math.sin(math.tau * 54.4 * t + 1.8 * math.sin(math.tau * 78.2 * t))
        L[i] = math.tanh((h1 * 0.8 + h2 * 0.5) * 1.8) * env
        R[i] = math.tanh((h3 * 0.8 + h2 * 0.5) * 1.8) * env
    write_wav("drone_eldritch.wav", L, R)

    # 17. voice_boss.wav — Armored Dark Sovereign resonant war-horn & metallic command pulse
    n = int(RATE * 0.92)
    ns = make_noise(617, n)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        lp += (ns[i] - lp) * 0.12
        f0 = 132.0 * math.exp(-0.9 * t) + 74.0
        horn = math.tanh((math.sin(math.tau * f0 * t) + 0.68 * math.sin(math.tau * f0 * 2.0 * t) + 0.42 * math.sin(math.tau * f0 * 3.0 * t)) * 2.1)
        env = min(1.0, t * 18.0) * math.exp(-2.8 * max(0.0, t - 0.14))
        sub = sub_drop(120.0, 42.0, 12.0, 4.2, t) * 0.72
        L[i] = (horn * 0.74 + sub + lp * 0.22) * env
        R[i] = (horn * 0.70 + sub + lp * 0.28) * env
    write_wav("voice_boss.wav", L, R)

    # 18. finisher_impact.wav — Iconic Anime Victory Finisher: Time-Stop Bass Drop + X-Slash + Crystal Shatter!
    n = int(RATE * 1.28)
    ns = make_noise(618, n)
    L, R = [0.0] * n, [0.0] * n
    lp = 0.0
    for i in range(n):
        t = i / RATE
        lp += (ns[i] - lp) * 0.15
        # Beat 0 (0.00s): Blinding Razor Cross-Slash
        slash = (math.sin(math.tau * 2680.0 * t + 1.5 * math.sin(math.tau * 4120.0 * t)) * 0.52 + ns[i] * 0.85) * math.exp(-18.0 * t)
        # Beat 1 (0.05s): Seismic Sub-Bass Anime Drop!
        sub = sub_drop(185.0, 26.0, 11.0, 2.2, max(0.0, t - 0.02)) * (1.25 if t >= 0.02 else 0.0)
        # Beat 2 (0.14s): Shimmering Crystalline Boss Shatter Cascade!
        tc = t - 0.14
        shatter_l = shatter_r = 0.0
        if tc >= 0.0:
            for k, f in enumerate([1640.0, 2460.0, 3296.0, 4420.0]):
                shatter_l += math.sin(math.tau * f * tc) * math.exp(-(3.4 + k * 0.9) * tc) * 0.18
                shatter_r += math.sin(math.tau * (f * 1.012) * tc) * math.exp(-(3.4 + k * 0.9) * tc) * 0.18
        L[i] = slash * 1.1 + sub + shatter_l + lp * math.exp(-4.2 * t) * 0.45
        R[i] = slash * 0.9 + sub + shatter_r + lp * math.exp(-4.2 * t) * 0.45
    write_wav("finisher_impact.wav", L, R)


if __name__ == "__main__":
    synth_elements()
    synth_weapons()
    synth_boss_roars_and_finisher()
    print("ALL_18_WAVE6C_AUDIO_OK")
