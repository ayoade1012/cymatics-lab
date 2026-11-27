"""Regenerate the official Sharp Studio brand assets from the chosen SVGs.

Chosen marks: Option 4 (app icon) + Option 6 (brand lockup).
Requires Inkscape on PATH and Pillow.
"""
from pathlib import Path
import json
import subprocess

from PIL import Image

BASE = Path(__file__).resolve().parent
ROOT = BASE.parent.parent
FINAL = BASE / "final"
FINAL.mkdir(exist_ok=True)


def export(svg_name: str, out: Path, width: int | None = None, height: int | None = None) -> None:
    cmd = ["inkscape", "--export-type=png", f"--export-filename={out}"]
    if width:
        cmd.append(f"--export-width={width}")
    if height:
        cmd.append(f"--export-height={height}")
    cmd.append(str(BASE / svg_name))
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def resized(source: Image.Image, path: Path, size: int) -> None:
    source.resize((size, size), Image.LANCZOS).save(path, optimize=True)


# --- App icon: flatten the rounded tile onto an opaque background so Apple
# (which rejects icons with alpha) and Google Play both accept it.
raw_icon = FINAL / "_icon_raw_1024.png"
export("sharp-studio-option-4.svg", raw_icon, width=1024)
rgba = Image.open(raw_icon).convert("RGBA")
opaque = Image.alpha_composite(Image.new("RGBA", rgba.size, (6, 16, 30, 255)), rgba).convert("RGB")
opaque.save(FINAL / "app-icon-1024.png", optimize=True)
resized(opaque, FINAL / "store-icon-512.png", 512)
resized(opaque, FINAL / "social-avatar-800.png", 800)
resized(opaque, FINAL / "favicon-64.png", 64)

# --- Android legacy launcher icons
android_densities = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
for folder, size in android_densities.items():
    target = ROOT / "android" / "app" / "src" / "main" / "res" / folder / "ic_launcher.png"
    resized(opaque, target, size)

# --- iOS app icons, driven by the asset catalogue so nothing is missed
appicons = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
catalogue = json.loads((appicons / "Contents.json").read_text())
for entry in catalogue["images"]:
    base_size = float(entry["size"].split("x")[0])
    scale = int(entry["scale"].rstrip("x"))
    resized(opaque, appicons / entry["filename"], round(base_size * scale))

# --- Web demo icons
resized(opaque, ROOT / "web" / "favicon.png", 16)
for size in (192, 512):
    resized(opaque, ROOT / "web" / "icons" / f"Icon-{size}.png", size)
    resized(opaque, ROOT / "web" / "icons" / f"Icon-maskable-{size}.png", size)

# --- Brand lockup and store feature graphic
export("sharp-studio-option-6.svg", FINAL / "brand-lockup-1024.png", width=1024)
export("feature-graphic.svg", FINAL / "feature-graphic-1024x500.png", width=1024, height=500)

raw_icon.unlink()
(BASE / "test-export.png").unlink(missing_ok=True)
print("Generated:", ", ".join(sorted(p.name for p in FINAL.iterdir())))
