"""Original, consistent illustrated game scenes for the optional story series."""
from __future__ import annotations

import hashlib
import math
import random
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

from autoshorts.services.renderer import _find_ffmpeg

WIDTH, HEIGHT, FPS = 360, 640, 15


def _character(draw: ImageDraw.ImageDraw, x: float, y: float, step: float) -> None:
    """Sheru, an original recurring avatar with a teal jacket and orange scarf."""
    def box(a, b, c, d, fill, radius=0):
        coords = (x + a, y + b, x + c, y + d)
        if radius:
            draw.rounded_rectangle(coords, radius=radius, fill=fill)
        else:
            draw.rectangle(coords, fill=fill)

    swing = math.sin(step) * 7
    draw.ellipse((x-31, y+85, x+32, y+98), fill="#485064")
    box(-18, 52, -2, 88+swing, "#26334e", 5)
    box(3, 52, 19, 88-swing, "#344463", 5)
    box(-23, 83+swing, -1, 94+swing, "#202639", 4)
    box(2, 83-swing, 24, 94-swing, "#202639", 4)
    box(-26, 19+swing/2, -14, 55+swing/2, "#16797c", 6)
    box(15, 19-swing/2, 27, 55-swing/2, "#21999a", 6)
    box(-26, 51+swing/2, -15, 61+swing/2, "#c58255", 5)
    box(16, 51-swing/2, 27, 61-swing/2, "#e1a374", 5)
    box(-19, 15, 19, 59, "#16878b", 9)
    box(-3, 24, 1, 57, "#0c6067", 2)
    box(-15, 39, -6, 45, "#38a6a5", 2)
    box(-14, 12, 15, 26, "#f58a32", 5)
    draw.polygon([(x+8,y+19),(x+23,y+24),(x+30,y+42),(x+17,y+37)], fill="#e97925")
    box(-20, -16, 20, 17, "#d99968", 13)
    box(-23, -5, -16, 5, "#bf7851", 4)
    box(16, -5, 23, 5, "#d99968", 4)
    draw.polygon([(x-21,y-1),(x-23,y-17),(x-13,y-25),(x+1,y-28),(x+22,y-20),(x+21,y-7),(x+11,y-15),(x-2,y-9)], fill="#242434")
    box(-12, -3, -8, 3, "#292535", 2)
    box(7, -3, 11, 3, "#292535", 2)
    draw.arc((x-6,y+2,x+8,y+11), 10, 150, fill="#79442f", width=2)


def _scene(index: int, seed: int, keyword: str, frame: int) -> Image.Image:
    rng = random.Random(seed + index)
    image = Image.new("RGB", (WIDTH, HEIGHT), "#a9dafa")
    d = ImageDraw.Draw(image)
    for y in range(300):
        f = y / 300
        d.line((0,y,WIDTH,y), fill=(int(112+100*f),int(181+49*f),int(239-17*f)))
    drift = int(12 * math.sin(frame / FPS * .5))
    for cx, cy in [(45,60),(235,95),(330,42)]:
        d.ellipse((cx-26+drift,cy,cx+25+drift,cy+11), fill="#effaff")
        d.ellipse((cx-10+drift,cy-8,cx+13+drift,cy+8), fill="#effaff")
    d.rectangle((0,260,360,640), fill="#89bf75")
    d.polygon([(0,345),(360,300),(360,500),(0,550)], fill="#c7bfaa")
    d.polygon([(0,390),(360,347),(360,470),(0,525)], fill="#667482")
    for x in range(-30,390,55):
        d.line((x,451-x*.12,x+24,448-x*.12), fill="#f2df8a", width=3)
    colors = ["#f0a267", "#87b6d4", "#dd9db6", "#e5c779"]
    for j, x in enumerate(range(-15,380,72)):
        h = rng.randint(60,130)
        top = 267-h
        color = colors[(j+index) % len(colors)]
        d.rectangle((x,top,x+58,269), fill=color)
        d.polygon([(x,top),(x+10,top-9),(x+68,top-9),(x+58,top)], fill="#76677b")
        d.polygon([(x+58,top),(x+68,top-9),(x+68,260),(x+58,269)], fill="#756a78")
        for wy in range(top+13,251,23):
            for wx in (x+8,x+30):
                d.rounded_rectangle((wx,wy,wx+13,wy+13), radius=2, fill="#416582")
                d.line((wx+2,wy+3,wx+11,wy+3), fill="#9ed1df", width=2)
    # A different foreground landmark for each kind of story scene.
    term = keyword.lower()
    if any(w in term for w in ("shop", "market", "food", "burger", "store")):
        d.rectangle((12,300,105,362), fill="#e5a46d")
        d.rectangle((22,319,94,360), fill="#416582")
        for x in range(12,105,12):
            d.polygon([(x,295),(x+10,295),(x+14,309),(x,309)], fill="#fff0ca" if x%24 else "#e85b63")
    elif any(w in term for w in ("car", "bike", "vehicle", "drive", "garage")):
        d.rounded_rectangle((24,319,120,348), radius=9, fill="#e86943")
        d.polygon([(44,319),(57,305),(91,305),(105,320)], fill="#e86943")
        d.polygon([(61,309),(87,309),(98,319),(53,319)], fill="#50748e")
        for x in (38,95):
            d.ellipse((x,339,x+15,354), fill="#293346")
    else:
        for x, y in ((25,327),(310,305)):
            d.rectangle((x-3,y,x+3,y+27), fill="#805a45")
            d.ellipse((x-19,y-29,x+19,y+8), fill="#4d9c69")
            d.ellipse((x-15,y-28,x+5,y-10), fill="#7fbd73")
    d.polygon([(0,555),(360,495),(360,640),(0,640)], fill="#a9a18e")
    for x in range(-60,420,48):
        d.line((x,558-x*.16,x+30,610-x*.16), fill="#938b7b", width=1)
    t = frame / FPS
    x = 170 + 49 * math.sin(t*.65 + index)
    _character(d, x, 382 + 3*math.sin(t*8), t*8)
    d.rounded_rectangle((12,12,111,35), radius=8, fill="#273d57")
    d.text((21,18), "SHERU  |  STORY", fill="#fff0b8")
    return image


def create_game_story_clips(keywords: list[str], topic: str, output_dir: Path) -> list[Path]:
    """Stream frames to FFmpeg without retaining the animation in memory."""
    output_dir.mkdir(parents=True, exist_ok=True)
    seed = int.from_bytes(hashlib.sha256(topic.encode()).digest()[:4], "big")
    clips = []
    for index in range(3):
        path = output_dir / f"game_story_{index}.mp4"
        keyword = keywords[index % len(keywords)] if keywords else topic
        cmd = [_find_ffmpeg(), "-y", "-loglevel", "error", "-f", "rawvideo",
               "-pix_fmt", "rgb24", "-s", f"{WIDTH}x{HEIGHT}", "-r", str(FPS),
               "-i", "-", "-an", "-c:v", "libx264", "-threads", "1", "-preset", "ultrafast",
               "-pix_fmt", "yuv420p", str(path)]
        proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)
        try:
            assert proc.stdin is not None
            for frame in range(FPS * 12):
                proc.stdin.write(_scene(index, seed, keyword, frame).tobytes())
            proc.stdin.close()
            error = proc.stderr.read() if proc.stderr else b""
            if proc.wait() != 0:
                raise RuntimeError(f"Game scene encoding failed: {error.decode(errors='replace')}")
        except BaseException:
            proc.kill()
            proc.wait()
            raise
        finally:
            if proc.stderr:
                proc.stderr.close()
        clips.append(path)
    return clips
