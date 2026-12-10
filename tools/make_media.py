"""Build the watch animation frames and launcher icon.

    python tools/make_media.py --video "C:/path/IT band reel.mp4"   # frames from your reel
    python tools/make_media.py                                      # drawn placeholder cards

Writes resources-media/ (bitmaps + XML) and source-media/Media.mc (frame lookup).
Both folders are git-ignored: the reel belongs to its creator, so frames cut from it
never go into the public repo.

The default timings fit the "IT Band Syndrome Rehab & Exercises" reel (28 s, 1080x1920,
7 moves). For a different video, pass --segments "start-end,start-end,..." (seconds, 7 entries).
"""
import argparse
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "resources-media")
SRC = os.path.join(ROOT, "source-media")

# Same order as Program.mc KNEE_MOVES media index.
MOVES = ["Split squat", "Thomas stretch", "Hip ext + abd", "Foot-wall RDL",
         "Bridge squeeze", "Slider lunge", "Step-down"]
SEGMENTS = [(3.8, 6.3), (6.9, 11.9), (12.4, 14.9), (15.4, 17.9),
            (18.4, 20.9), (21.9, 24.9), (25.4, 27.5)]
FRAMES = 6
W, H = 180, 240              # fits inside the 390 px round screen with text above and below
CROP = "crop=1080:1440:0:400"  # keeps the whole body, drops most captions


def font(size):
    for name in ("arialbd.ttf", "DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def placeholder(text, path):
    im = Image.new("RGB", (W, H), (20, 24, 32))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([4, 4, W - 5, H - 5], 18, outline=(90, 200, 120), width=3)
    f = font(22)
    words, lines, cur = text.split(), [], ""
    for w in words:
        if d.textlength((cur + " " + w).strip(), font=f) > W - 24:
            lines.append(cur)
            cur = w
        else:
            cur = (cur + " " + w).strip()
    lines.append(cur)
    y = H // 2 - len(lines) * 14
    for ln in lines:
        d.text(((W - d.textlength(ln, font=f)) / 2, y), ln, fill=(230, 230, 230), font=f)
        y += 28
    im.save(path)


def icon(src, path):
    """60x60 launcher icon: a square crop of a reel frame, or a drawn barbell."""
    if src:
        im = Image.open(src).convert("RGB")
        s = min(im.size)
        im = im.crop(((im.width - s) // 2, 0, (im.width + s) // 2, s)).resize((60, 60), Image.LANCZOS)
    else:
        im = Image.new("RGB", (60, 60), (20, 24, 32))
        d = ImageDraw.Draw(im)
        d.rectangle([8, 28, 52, 32], fill=(220, 220, 220))
        for x in (10, 44):
            d.rectangle([x, 16, x + 6, 44], fill=(90, 200, 120))
    im.save(path)


def extract(video, segs, tmp):
    paths = []
    for m, (a, b) in enumerate(segs):
        row = []
        for f in range(FRAMES):
            t = a + (b - a) * f / (FRAMES - 1)
            out = os.path.join(tmp, f"it_{m}_{f}.png")
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t:.2f}", "-i", video,
                            "-frames:v", "1", "-vf", f"{CROP},scale={W}:{H}:flags=lanczos", out],
                           check=True)
            row.append(out)
        paths.append(row)
    return paths


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--video")
    ap.add_argument("--segments")
    a = ap.parse_args()
    segs = SEGMENTS
    if a.segments:
        segs = [tuple(float(x) for x in s.split("-")) for s in a.segments.split(",")]
        if len(segs) != len(MOVES):
            sys.exit(f"need {len(MOVES)} segments")

    for d in (RES, SRC):
        shutil.rmtree(d, ignore_errors=True)
    os.makedirs(os.path.join(RES, "drawables"))
    os.makedirs(SRC)

    with tempfile.TemporaryDirectory() as tmp:
        if a.video:
            frames = extract(a.video, segs, tmp)
        else:
            frames = []
            for m, name in enumerate(MOVES):
                p = os.path.join(tmp, f"it_{m}_0.png")
                placeholder(name, p)
                frames.append([p])
        xml, rows = ['<drawables>'], []
        for m, row in enumerate(frames):
            ids = []
            for f, p in enumerate(row):
                name = f"it_{m}_{f}.jpg"
                Image.open(p).convert("RGB").save(os.path.join(RES, "drawables", name), quality=82)
                xml.append(f'    <bitmap id="It{m}_{f}" filename="{name}" packingFormat="jpg" />')
                ids.append(f"Rez.Drawables.It{m}_{f}")
            rows.append("[" + ", ".join(ids) + "]")
        icon(frames[0][-1] if a.video else None, os.path.join(RES, "drawables", "launcher_icon.png"))
        xml.append('    <bitmap id="LauncherIcon" filename="launcher_icon.png" />')
        xml.append('</drawables>')
        with open(os.path.join(RES, "drawables", "drawables.xml"), "w") as fh:
            fh.write("\n".join(xml) + "\n")

    with open(os.path.join(SRC, "Media.mc"), "w") as fh:
        fh.write("// Generated by tools/make_media.py. Do not edit.\n"
                 "import Toybox.Lang;\nimport Toybox.WatchUi;\n\n"
                 "module Media {\n"
                 f"    const FROM_VIDEO = {'true' if a.video else 'false'};\n"
                 "    function frames(m as Number) as Array<ResourceId> {\n"
                 "        var all = [\n            " + ",\n            ".join(rows) + "\n        ];\n"
                 "        return all[m] as Array<ResourceId>;\n    }\n}\n")
    n = sum(len(r) for r in frames)
    print(f"{n} frames ({'video' if a.video else 'placeholders'}) -> resources-media/, source-media/Media.mc")


if __name__ == "__main__":
    main()
