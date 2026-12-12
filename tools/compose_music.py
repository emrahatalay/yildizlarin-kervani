"""Yıldızların Kervanı müziği: sakin, sazsız, Hicaz makamında ney benzeri flüt + dem + (oyunda) yumuşak def.

Kullanım:
    tools/.venv/bin/python tools/compose_music.py

Çıktı: assets/audio/music/music_menu.wav (defsiz) ve music_game.wav (defli), ikisi de dikişsiz döngü.
Ezgiyi değiştirmek için MELODY listesini düzenle: (yarım ton, vuruş). Yarım ton D4'e göre; None = sus.
"""
from __future__ import annotations

import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "audio" / "music"
SR = 32000
BPM = 66
BEAT = 60.0 / BPM
D4 = 293.66

# Hicaz dizisi D'den: D Eb F# G A Bb C D  ->  0 1 4 5 7 8 10 12
MELODY: list[tuple[int | None, float]] = [
    # A
    (7, 2), (5, 1), (4, 1),
    (5, 1.5), (4, 0.5), (1, 1), (0, 1),
    (None, 2), (0, 1), (1, 1),
    (4, 3), (None, 1),
    # B
    (7, 2), (8, 1), (7, 1),
    (5, 1), (7, 1), (4, 2),
    (5, 0.5), (4, 0.5), (1, 1), (0, 2),
    (None, 4),
    # C
    (12, 2), (10, 1), (8, 1),
    (7, 3), (5, 1),
    (4, 1), (5, 1), (7, 2),
    (None, 4),
    # D
    (7, 1), (5, 1), (4, 1), (1, 1),
    (0, 2), (1, 1), (4, 1),
    (5, 1), (4, 1), (1, 2),
    (0, 3), (None, 1),
]
BARS = 16
# Dem (drone) kök sesleri, 4'er ölçü: D, D, G, D
DRONE_ROOTS = [0, 0, 5, 0]

TOTAL_BEATS = BARS * 4
N = int(round(TOTAL_BEATS * BEAT * SR))
rng = np.random.default_rng(7)


def hz(semi: float, base: float = D4) -> float:
    return base * 2 ** (semi / 12)


def lowpass(x: np.ndarray, cutoff: float) -> np.ndarray:
    """Tek kutuplu alçak geçiren (FFT ile, döngüsel)."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) / np.sqrt(1 + (f / cutoff) ** 4), len(x))


def ney_note(freq: float, dur: float) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    # yavaş başlayan vibrato, ney gibi
    vib = 1 + 0.006 * np.sin(2 * np.pi * 5.2 * t) * np.clip((t - 0.25) / 0.4, 0, 1)
    phase = 2 * np.pi * np.cumsum(freq * vib) / SR
    tone = np.sin(phase) + 0.18 * np.sin(2 * phase) + 0.06 * np.sin(3 * phase)
    noise = rng.standard_normal(n)
    breath = (lowpass(noise, freq * 1.6) - lowpass(noise, freq * 0.6)) * 0.12  # notanın çevresinde dar bant
    attack = np.clip(t / 0.12, 0, 1)
    release = np.clip((dur - t) / 0.25, 0, 1)
    env = attack * release * (0.85 + 0.15 * np.exp(-t * 2))
    return (tone * 0.8 + breath * (0.5 + 0.5 * np.exp(-t * 6))) * env


def melody_track() -> np.ndarray:
    out = np.zeros(N)
    pos = 0.0
    for semi, beats in MELODY:
        dur = beats * BEAT
        if semi is not None:
            note = ney_note(hz(semi), dur + 0.15)
            i = int(pos * SR)
            end = min(i + len(note), N)
            out[i:end] += note[: end - i]
        pos += dur
    assert abs(pos - TOTAL_BEATS * BEAT) < 1e-6, f"ezgi {pos / BEAT} vuruş, {TOTAL_BEATS} olmalı"
    return out


def drone_track() -> np.ndarray:
    t = np.arange(N) / SR
    seg = N // len(DRONE_ROOTS)
    out = np.zeros(N)
    for k, root in enumerate(DRONE_ROOTS):
        part = np.zeros(N)
        for semi, amp in ((root - 24, 1.0), (root - 17, 0.6), (root - 12, 0.35)):
            f = hz(semi)
            part += amp * (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 1.003 * t))
        # bölümler arasında yumuşak geçiş (döngüsel)
        center = (k + 0.5) * seg
        dist = np.minimum(np.abs(np.arange(N) - center), N - np.abs(np.arange(N) - center))
        w = np.clip(1 - (dist - seg / 2) / (seg * 0.25), 0, 1)
        out += part * w
    swell = 0.8 + 0.2 * np.sin(2 * np.pi * t / (8 * BEAT))
    return lowpass(out * swell, 900)


def drum_track() -> np.ndarray:
    out = np.zeros(N)
    hit_len = int(0.6 * SR)
    t = np.arange(hit_len) / SR
    low = np.sin(2 * np.pi * (62 + 40 * np.exp(-t * 30)) * t) * np.exp(-t * 7)
    tap = lowpass(rng.standard_normal(hit_len), 2500) * np.exp(-t * 40) * 0.25
    # yavaş kervan adımı: 1. vuruş dum, 3. vuruş hafif tek
    for beat in range(TOTAL_BEATS):
        b = beat % 4
        if b in (0, 2):
            gain = 1.0 if b == 0 else 0.55
            hit = low * gain if b == 0 else (low * 0.5 + tap) * gain
            i = int(beat * BEAT * SR)
            idx = (np.arange(hit_len) + i) % N
            out[idx] += hit
    return out


def reverb(x: np.ndarray, seconds: float = 2.8, mix: float = 0.35) -> np.ndarray:
    """Döngüsel FFT evrişimiyle oda yankısı: kuyruk döngünün başına sarılır, dikiş olmaz."""
    n_ir = int(seconds * SR)
    t = np.arange(n_ir) / SR
    ir = lowpass(rng.standard_normal(n_ir), 3500) * np.exp(-t * 6.9 / seconds)
    ir /= np.sqrt(np.sum(ir ** 2))
    pad = np.zeros(N)
    pad[:n_ir] = ir
    wet = np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(pad), N)
    return x * (1 - mix) + wet * mix


def master(x: np.ndarray) -> np.ndarray:
    x = x / np.max(np.abs(x)) * 0.8
    return np.tanh(x * 1.1) / np.tanh(1.1) * 0.85


def export(x: np.ndarray, name: str) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    wav = OUT / f"{name}.wav"
    pcm = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print(f"-> {wav.relative_to(ROOT)} ({N / SR:.1f} sn)")


def main() -> None:
    melody = melody_track()
    drone = drone_track()
    drum = drum_track()
    base = reverb(melody * 0.55 + drone * 0.5)
    export(master(base), "music_menu")
    export(master(base + reverb(drum, 1.2, 0.2) * 0.45), "music_game")


if __name__ == "__main__":
    main()
