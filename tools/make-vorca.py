#!/usr/bin/env python3
"""Draw VorcaOS's artwork: the white V logo, app icon, black wallpaper, boot, login and installer pictures.

Run from the repository root:  python3 tools/make-vorca.py   (needs rsvg-convert and Pillow)
Run it after tools/make-assets.py, which draws the older sky wallpapers.
"""
import subprocess
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
INC = ROOT / "package/skyline-desktop"
WP = INC / "usr/share/wallpapers"

# A V in a 120 x 120 box. The right arm curves back like an orca's fin.
MARK = "M14 22 H40 L62 74 C68 52 82 32 108 22 C92 44 84 70 74 100 H50 Z"


def logo(back=False, pad=0):
    tile = '<rect width="120" height="120" rx="24" fill="#000"/>' if back else ""
    move = f'transform="translate({pad} {pad}) scale({(120 - 2 * pad) / 120})"'
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="120" height="120" viewBox="0 0 120 120">{tile}'
            f'<path {move} fill="#FFF" d="{MARK}"/></svg>\n')


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def render(svg, out, size):
    out.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), "-o", str(out)], input=svg.encode(), check=True)


def wallpaper(w=3840, h=2160):
    """Black, with two soft gray fins of light. A little grain keeps the gradients free of bands."""
    small = Image.new("L", (w // 4, h // 4), 0)
    d = ImageDraw.Draw(small)
    W, H = small.size
    for x, reach, tone in ((0.60, 0.42, 62), (0.76, 0.30, 40)):
        pts = []
        for i in range(61):
            t = i / 60
            pts.append((W * (x + reach * t ** 1.8), H * (1.05 - 1.0 * t)))
        for i in range(60, -1, -1):
            t = i / 60
            pts.append((W * (x + 0.16 + (reach - 0.16) * t ** 0.9), H * (1.05 - 1.0 * t)))
        layer = Image.new("L", small.size, 0)
        ImageDraw.Draw(layer).polygon(pts, fill=tone)
        fade = Image.linear_gradient("L").resize(small.size)
        layer = ImageChops.multiply(layer.filter(ImageFilter.GaussianBlur(5)), fade)
        glow = ImageChops.multiply(layer.filter(ImageFilter.GaussianBlur(46)), fade)
        small = ImageChops.add(small, ImageChops.add(layer, glow))
    del d
    big = small.resize((w, h), Image.BICUBIC)
    grain = Image.effect_noise((w, h), 1).point(lambda v: 1 if v > 128 else 0)
    big = ImageChops.add(big, grain)
    return big


def words(out, text="Starting VorcaOS"):
    font = ImageFont.load_default(26)
    for path in ("/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf",
                 "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if Path(path).exists():
            font = ImageFont.truetype(path, 26)
            break
    box = font.getbbox(text)
    im = Image.new("RGBA", (box[2] + 8, box[3] + 10), (0, 0, 0, 0))
    ImageDraw.Draw(im).text((4, 4), text, font=font, fill=(200, 200, 200, 255))
    im.save(out)


def bar(out, color):
    im = Image.new("RGBA", (240 * 4, 4 * 4), (0, 0, 0, 0))
    ImageDraw.Draw(im).rounded_rectangle((0, 0, 959, 15), radius=8, fill=color)
    im.resize((240, 4), Image.LANCZOS).save(out)


def cover(im, size, out):
    s = max(size[0] / im.width, size[1] / im.height)
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    x, y = (im.width - size[0]) // 2, (im.height - size[1]) // 2
    out.parent.mkdir(parents=True, exist_ok=True)
    im.crop((x, y, x + size[0], y + size[1])).convert("RGB" if out.suffix == ".jpg" else im.mode).save(out, optimize=True)


def branded(im, size, out):
    cover(im, size, out)
    base = Image.open(out).convert("RGBA")
    tmp = out.with_suffix(".tmp.png")
    render(logo(), tmp, size[1] // 3)
    mark = Image.open(tmp).convert("RGBA")
    base.alpha_composite(mark, ((size[0] - mark.width) // 2, (size[1] - mark.height) // 2))
    base.convert("RGB").save(out, optimize=True)
    tmp.unlink()


def preview(im):
    out = INC / "usr/share/skyline/previews/layout-vorca.png"
    cover(im, (320, 180), out)
    p = Image.open(out).convert("RGB")
    d = ImageDraw.Draw(p)
    d.rectangle((0, 72, 116, 167), fill=(20, 20, 20))
    for r in range(5):
        d.rectangle((14, 80 + r * 16, 20, 86 + r * 16), fill=(220, 220, 220))
        d.rectangle((25, 82 + r * 16, 50, 84 + r * 16), fill=(120, 120, 120))
    for r in range(4):
        for c in range(2):
            d.rectangle((60 + c * 26, 79 + r * 21, 83 + c * 26, 97 + r * 21), fill=(48, 48, 48))
    d.rectangle((0, 168, 320, 180), fill=(0, 0, 0))
    d.line((5, 171, 8, 177, 11, 171), fill="white", width=2)
    d.rectangle((16, 170, 70, 178), fill=(34, 34, 34))
    for i in range(5):
        d.rectangle((78 + i * 12, 171, 84 + i * 12, 177), fill=(190, 190, 190))
    d.rectangle((292, 172, 312, 176), fill=(150, 150, 150))
    p.save(out, optimize=True)


def main():
    icons = INC / "usr/share/icons/hicolor"
    write(icons / "scalable/apps/skyline.svg", logo(back=True, pad=22))
    write(icons / "scalable/apps/vorca-start.svg", logo(pad=2))
    for size in (16, 22, 24, 32, 48, 64, 128, 256):
        render(logo(back=True, pad=22 if size >= 48 else 14), icons / f"{size}x{size}/apps/skyline.png", size)
    # The folder-icon theme has its own copies of the start and distributor logos.
    sky = INC / "usr/share/icons/SkyLine"
    for f in [sky / "apps/scalable/skyline.svg", *(sky / "places/scalable").glob("start-here*.svg"),
              sky / "places/scalable/distributor-logo.svg"]:
        write(f, logo(back=True, pad=22))
    write(INC / "usr/share/pixmaps/skyline-logo.svg", logo(back=True, pad=22))
    write(INC / "usr/share/pixmaps/vorca-logo.svg", logo())
    render(logo(back=True, pad=22), INC / "usr/share/pixmaps/skyline-logo.png", 256)
    render(logo(back=True, pad=22), INC / "usr/share/skyline/logo.png", 128)

    im = wallpaper()
    pkg = WP / "SkyLine-Vorca"
    cover(im, (3840, 2160), pkg / "contents/images/3840x2160.png")
    cover(im, (1920, 1080), pkg / "contents/images/1920x1080.png")
    cover(im, (400, 225), pkg / "contents/screenshot.png")
    write(pkg / "metadata.json",
          '{\n  "KPlugin": {\n    "Authors": [{"Name": "VorcaOS"}],\n    "Id": "SkyLine-Vorca",\n'
          '    "License": "CC-BY-SA-4.0",\n    "Name": "VorcaOS Black"\n  }\n}\n')

    laf = INC / "usr/share/plasma/look-and-feel/org.skyline.desktop/contents"
    branded(im, (400, 225), laf / "previews/preview.png")
    cover(im, (1920, 1080), laf / "previews/fullscreenpreview.jpg")
    write(laf / "splash/images/logo.svg", logo())

    ply = INC / "usr/share/plymouth/themes/skyline"
    render(logo(), ply / "logo.png", 160)
    bar(ply / "bar-bg.png", (48, 48, 48, 255))
    bar(ply / "bar-fill.png", (255, 255, 255, 255))
    words(ply / "booting.png")

    cal = INC / "etc/calamares/branding/skyline"
    render(logo(back=True, pad=22), cal / "logo.png", 256)
    branded(im, (800, 400), cal / "welcome.png")
    for i in (1, 2, 3):
        branded(im, (800, 450), cal / f"slide{i}.png")
    cover(im, (640, 480), ROOT / "assets/boot-splash.png")
    preview(im)
    print("VorcaOS artwork drawn.")


if __name__ == "__main__":
    main()
