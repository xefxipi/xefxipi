# tools/piano.py — synthesises a soft, sad-but-warm piano bed (no copyright) -> assets/audio/piano.wav
# usage: python tools/piano.py 75      (length in seconds, >= video length + 2)
import numpy as np, sys, wave
SR, L = 44100, float(sys.argv[1]) if len(sys.argv) > 1 else 75
t_all = int(SR * L); out = np.zeros(t_all)
def note(f, start, dur, vel):
    n = int(SR * dur); t = np.arange(n) / SR
    env = np.exp(-t * 2.2) * (1 - np.exp(-t * 400))
    s = sum(a * np.sin(2 * np.pi * f * k * t) for k, a in [(1, 1.0), (2, 0.42), (3, 0.18), (4, 0.08), (5, 0.04)])
    s += 0.15 * np.sin(2 * np.pi * f * 1.003 * t)
    i0 = int(start * SR); i1 = min(t_all, i0 + n)
    out[i0:i1] += vel * (s * env)[: i1 - i0]
def hz(m): return 440 * 2 ** ((m - 69) / 12)
# I - vi - IV - V in C (Am, F, G) — 4 s per chord, arpeggio + bass + light melody
chords = [[48, 55, 60, 64, 67], [45, 52, 57, 60, 64], [41, 48, 53, 57, 60], [43, 50, 55, 59, 62]]
mel = [76, 74, 72, 74, 72, 71, 69, 67]
t, i = 0.0, 0
while t < L - 1:
    ch = chords[i % 4]
    note(hz(ch[0] - 12), t, 4.5, 0.32)
    for k, m in enumerate([ch[1], ch[2], ch[3], ch[4], ch[3], ch[2], ch[3], ch[4]]):
        note(hz(m), t + k * 0.5, 2.5, 0.16 if k % 2 else 0.2)
    if i % 2 == 1: note(hz(mel[(i // 2) % len(mel)]), t + 1.0, 3.0, 0.14)
    t += 4.0; i += 1
# soft room reverb (comb + allpass-ish smearing)
rev = np.zeros_like(out)
for d, g in [(0.031, 0.5), (0.047, 0.4), (0.071, 0.33), (0.113, 0.25)]:
    k = int(d * SR); rev[k:] += g * out[:-k]
out = out + 0.35 * rev
fade = int(2.0 * SR); out[-fade:] *= np.linspace(1, 0, fade); out[: int(0.5 * SR)] *= np.linspace(0, 1, int(0.5 * SR))
out = out / (np.max(np.abs(out)) + 1e-9) * 0.7
st = np.stack([out, np.roll(out, int(0.012 * SR))], 1)
with wave.open("assets/audio/piano.wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((st * 32767).astype(np.int16).tobytes())
print("assets/audio/piano.wav", L, "s")
