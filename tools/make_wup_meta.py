#!/usr/bin/env python3
"""Generate the Wii U WUP meta files (TGAs, boot movie, boot sound) from
assets/resources/{icon,banner}.png and audio.wav.

Needs ffmpeg (and libx264 for the boot movie) on PATH or via FFMPEG env var.
Usage: make_wup_meta.py [resources_dir]
"""
import os
import shutil
import struct
import subprocess
import sys

FFMPEG = os.environ.get("FFMPEG") or shutil.which("ffmpeg") or r"C:\Users\sylvi\Downloads\BFSTMConverter\ffmpeg.exe"
FOOTER = b"\x00" * 8 + b"TRUEVISION-XFILE.\x00"


def raw_frame(png, w, h, pix_fmt, mode="scale"):
    vf = f"scale={w}:{h}:flags=lanczos" if mode == "scale" else f"scale={w}:{h}:flags=neighbor"
    out = subprocess.check_output([FFMPEG, "-v", "error", "-i", png, "-vf", vf,
                                   "-f", "rawvideo", "-pix_fmt", pix_fmt, "-"])
    assert len(out) == w * h * (4 if pix_fmt == "bgra" else 3), (len(out), w, h, pix_fmt)
    return out


def flip_rows(data, w, h, bpp):
    stride = w * bpp
    return b"".join(data[y * stride:(y + 1) * stride] for y in range(h - 1, -1, -1))


def write_tga(path, w, h, bpp, bgra_top_down):
    desc = 0x08 if bpp == 4 else 0x00
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, bpp * 8, desc)
    px = flip_rows(bgra_top_down, w, h, bpp)  # bottom-left origin
    with open(path, "wb") as f:
        f.write(header + px + FOOTER)
    print("wrote", path, w, h, bpp * 8, "bpp", os.path.getsize(path), "bytes")


def main():
    here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    wup = sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, "resources", "wup")
    os.makedirs(wup, exist_ok=True)
    icon_png = os.path.join(here, "assets", "resources", "icon.png")
    banner_png = os.path.join(here, "assets", "resources", "banner.png")
    audio_wav = os.path.join(here, "assets", "resources", "audio.wav")

    icon = raw_frame(icon_png, 128, 128, "bgra")
    write_tga(os.path.join(wup, "iconTex.tga"), 128, 128, 4, icon)

    tv = raw_frame(banner_png, 1280, 720, "bgr24")
    write_tga(os.path.join(wup, "bootTvTex.tga"), 1280, 720, 3, tv)

    drc = raw_frame(banner_png, 854, 480, "bgr24")
    write_tga(os.path.join(wup, "bootDrcTex.tga"), 854, 480, 3, drc)

    # bootLogoTex.tga: 170x42, 32-bit, icon centred
    side = 42
    small = raw_frame(icon_png, side, side, "bgra")
    canvas = bytearray(b"\x00\x00\x00\xff" * (170 * 42))
    x0 = (170 - side) // 2
    for y in range(side):
        di = (y * 170 + x0) * 4
        canvas[di:di + side * 4] = small[y * side * 4:(y + 1) * side * 4]
    write_tga(os.path.join(wup, "bootLogoTex.tga"), 170, 42, 4, bytes(canvas))

    # bootMovie.h264: 256x128 @ 29.97fps, 2s with fade in/out
    movie = os.path.join(wup, "bootMovie.h264")
    subprocess.check_call([
        FFMPEG, "-y", "-v", "error", "-loop", "1", "-framerate", "30000/1001", "-t", "2",
        "-i", banner_png,
        "-vf", "format=yuv420p,fade=t=in:st=0:d=0.35,fade=t=out:st=1.55:d=0.45",
        "-c:v", "libx264", "-profile:v", "high", "-level", "2.0", "-pix_fmt", "yuv420p",
        "-r", "30000/1001", "-x264-params", "keyint=150:min-keyint=25:scenecut=40:bframes=0:ref=2",
        "-b:v", "230k", "-maxrate", "300k", "-bufsize", "600k", "-f", "h264", movie])
    print("wrote", movie, os.path.getsize(movie), "bytes")

    # bootSound.btsnd: 48 kHz stereo 16-bit BE PCM from audio.wav
    sound = os.path.join(wup, "bootSound.btsnd")
    subprocess.check_call([sys.executable, os.path.join(here, "tools", "make_wiiu_boot_sound.py"),
                           "assets/resources/audio.wav", "resources/wup/bootSound.btsnd"], cwd=here)
    print("wrote", sound)


if __name__ == "__main__":
    main()
