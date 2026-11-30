#!/usr/bin/env python3
"""Convert the rendered entrance WAV (16-bit mono) to MP3 for the site.

    python -m pip install lameenc
    python tools/wav_to_mp3.py entrance.wav public/sound/welcome.mp3
"""
import sys
import wave

import lameenc


def main(src: str, dst: str) -> None:
    with wave.open(src, "rb") as w:
        if w.getsampwidth() != 2:
            sys.exit("expected 16-bit WAV")
        channels, rate, pcm = w.getnchannels(), w.getframerate(), w.readframes(w.getnframes())
    enc = lameenc.Encoder()
    enc.set_bit_rate(112)
    enc.set_in_sample_rate(rate)
    enc.set_channels(channels)
    enc.set_quality(2)
    data = enc.encode(pcm) + enc.flush()
    with open(dst, "wb") as f:
        f.write(data)
    print(f"wrote {dst}: {len(data) // 1024} KB")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
