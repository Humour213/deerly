# -*- coding: utf-8 -*-
"""生成鸿蒙端提示音（两个短促的正弦双音）：ding.wav / star.wav。
运行：python deerly/make-sounds.py
"""
import math
import os
import struct
import wave

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ROOT, 'harmony', 'entry', 'src', 'main', 'resources', 'rawfile')
RATE = 22050


def render(notes, total):
    n = int(RATE * total)
    buf = []
    for i in range(n):
        t = i / RATE
        v = 0.0
        for k, f in enumerate(notes):
            t0 = k * 0.09
            dt = t - t0
            if dt < 0 or dt > 0.27:
                continue
            if dt < 0.02:
                env = 0.0001 * ((0.11 / 0.0001) ** (dt / 0.02))
            else:
                env = 0.11 * ((0.0001 / 0.11) ** ((dt - 0.02) / 0.25))
            v += math.sin(2 * math.pi * f * dt) * env
        buf.append(max(-1.0, min(1.0, v)))
    return buf


def write_wav(path, samples):
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(s * 32767)) for s in samples))


def main():
    os.makedirs(OUT, exist_ok=True)
    write_wav(os.path.join(OUT, 'ding.wav'), render([660, 880], 0.42))
    write_wav(os.path.join(OUT, 'star.wav'), render([784, 1046], 0.42))
    print('sounds written to', OUT)


if __name__ == '__main__':
    main()
