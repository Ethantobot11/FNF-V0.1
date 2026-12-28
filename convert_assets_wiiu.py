#!/usr/bin/env python3
"""Prepare the FNF assets for the Wii U build.

The 3DS build converts every PNG to .t3x, every XML sprite atlas to .cea,
audio to .cwav and fonts to .bcfnt. The Wii U build (G2X-WiiU/SDL) uses the
original PNGu/XML/MP3/OGG assets like the desktop game; the only thing it
needs is a .cea per PNG+XML atlas (CitroAnimate's animation table), with the
atlas file name pointing at the PNG instead of the 3DS .t3x.
"""
import os
import re
import xml.etree.ElementTree as ET


def generate_cea(xml_path, png_path, name):
    tree = ET.parse(xml_path)
    lines = []
    counters = {}
    for sub in tree.getroot().findall(".//SubTexture"):
        x = float(sub.get("x", "0"))
        y = float(sub.get("y", "0"))
        w = float(sub.get("width", "0"))
        h = float(sub.get("height", "0"))
        fx = float(sub.get("frameX", "0"))
        fy = float(sub.get("frameY", "0"))
        fw = float(sub.get("frameWidth", str(w)))
        fh = float(sub.get("frameHeight", str(h)))
        frame_name = sub.get("name")
        m = re.search(r"^(.*?)(?:[_\-])?(\d+)$", frame_name)
        if m:
            anim = m.group(1).rstrip("_-")
            idx = counters.get(anim, 0)
            counters[anim] = idx + 1
            key = f"{anim}-{idx}"
        else:
            key = f"{frame_name}-0"
        lines.append(
            f"{name}.png?{int(x)}?{int(y)}?{int(w)}?{int(h)}?{int(fx)}?{int(fy)}?{int(fw)}?{int(fh)}?{key}"
        )
    lines.append("#scale=1.0")
    return "\n".join(lines) + "\n"


def main():
    if not os.path.isdir("assets"):
        print("No 'assets' directory found.")
        return
    count = 0
    for root, dirs, files in os.walk("assets"):
        for f in files:
            if not f.endswith(".xml"):
                continue
            name = f[:-4]
            xml_path = os.path.join(root, f)
            png_path = os.path.join(root, name + ".png")
            if not os.path.exists(png_path):
                continue
            # skip non-atlas XMLs (small ones with no SubTexture nodes)
            try:
                tree = ET.parse(xml_path)
            except Exception:
                continue
            if not tree.getroot().findall(".//SubTexture"):
                continue
            cea_path = os.path.join(root, name + ".cea")
            with open(cea_path, "w", encoding="utf-8") as out:
                out.write(generate_cea(xml_path, png_path, name))
            count += 1
    print(f"wrote {count} .cea animation tables")


if __name__ == "__main__":
    main()
