#!/usr/bin/env python3
"""Places the release artwork from docs/design/release/ into the Android and iOS projects.

Run locally from anywhere (needs Python 3 and Pillow; no network, no other inputs):

    python3 tool/place_release_art.py

It reads only `docs/design/release/` (see its README) and rewrites, deterministically:

* Android `android/app/src/main/res/`: `mipmap-*/ic_launcher.png` (legacy rounded icon),
  `ic_launcher_foreground.png`, `ic_launcher_monochrome.png`, and the splash images
  `drawable-*/splash_logo.png` (pre-Android 12, full-colour logo) and `splash_icon.png`
  (Android 12+, feather only).
* iOS `ios/Runner/Assets.xcassets/`: `AppIcon.appiconset` (1024 any without alpha, dark and tinted
  appearances, Xcode 16 single-size `Contents.json`) and `LaunchImage.imageset` (200/400/600 px).

The generated files are committed, so CI needs no image tools. XML and storyboard edits (the
`<monochrome>` layer, the white `splash_background`, the launch storyboard) are made by hand and are
not touched here. The script ends by checking sizes, modes and the missing alpha of the iOS icon.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "docs" / "design" / "release"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
XCASSETS = ROOT / "ios" / "Runner" / "Assets.xcassets"

# density -> scale relative to mdpi
DENSITIES = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}

# The legacy launcher icon is a rounded square (the old icon's corner radius was ~15% of its side).
LEGACY_CORNER_RADIUS = 0.15
SUPERSAMPLE = 4


def px(dp: float, scale: float) -> int:
    return int(dp * scale + 0.5)


def load(path: Path) -> Image.Image:
    image = Image.open(path)
    image.load()
    return image


def save_png(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, format="PNG", optimize=True)


def resized(image: Image.Image, size: tuple[int, int]) -> Image.Image:
    if image.size == size:
        return image.copy()
    return image.resize(size, Image.LANCZOS)


def rounded(image: Image.Image, radius_ratio: float) -> Image.Image:
    size = image.size[0]
    big = size * SUPERSAMPLE
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, big - 1, big - 1), radius=round(big * radius_ratio), fill=255
    )
    mask = mask.resize((size, size), Image.LANCZOS)
    result = image.convert("RGBA")
    result.putalpha(mask)
    return result


def place_android() -> None:
    icon = ART / "app-icon"
    ios_icon = load(icon / "ios" / "AppIcon-1024.png").convert("RGB")
    foreground = load(icon / "android" / "ic_launcher_foreground_1024.png").convert("RGBA")
    monochrome = load(icon / "android" / "ic_launcher_monochrome_1024.png").convert("RGBA")
    splash_icon = load(ART / "splash" / "android12-splash-icon.png").convert("RGBA")
    splash_logo = load(ART / "splash" / "splash-logo-800.png").convert("RGBA")
    logo_w, logo_h = splash_logo.size

    for name, scale in DENSITIES.items():
        mipmap = RES / f"mipmap-{name}"
        legacy = px(48, scale)
        layer = px(108, scale)
        save_png(rounded(resized(ios_icon, (legacy, legacy)), LEGACY_CORNER_RADIUS),
                 mipmap / "ic_launcher.png")
        save_png(resized(foreground, (layer, layer)), mipmap / "ic_launcher_foreground.png")
        save_png(resized(monochrome, (layer, layer)), mipmap / "ic_launcher_monochrome.png")

        drawable = RES / f"drawable-{name}"
        icon_side = px(288, scale)
        save_png(resized(splash_icon, (icon_side, icon_side)), drawable / "splash_icon.png")
        width = px(200, scale)
        height = int(logo_h * width / logo_w + 0.5)
        save_png(resized(splash_logo, (width, height)), drawable / "splash_logo.png")


def place_ios() -> None:
    icon = ART / "app-icon" / "ios"
    appiconset = XCASSETS / "AppIcon.appiconset"
    # Apple rejects an alpha channel on the "any" icon, so it is saved as RGB.
    save_png(load(icon / "AppIcon-1024.png").convert("RGB"), appiconset / "AppIcon-1024.png")
    save_png(load(icon / "AppIcon-1024-dark.png").convert("RGBA"), appiconset / "AppIcon-1024-dark.png")
    save_png(load(icon / "AppIcon-1024-tinted.png").convert("RGB"), appiconset / "AppIcon-1024-tinted.png")

    def entry(filename: str, appearance: str | None) -> dict:
        data: dict = {}
        if appearance:
            data["appearances"] = [{"appearance": "luminosity", "value": appearance}]
        data.update(
            {"filename": filename, "idiom": "universal", "platform": "ios", "size": "1024x1024"}
        )
        return data

    contents = {
        "images": [
            entry("AppIcon-1024.png", None),
            entry("AppIcon-1024-dark.png", "dark"),
            entry("AppIcon-1024-tinted.png", "tinted"),
        ],
        "info": {"author": "xcode", "version": 1},
    }
    (appiconset / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n", encoding="utf-8")

    # The old per-size PNGs are no longer referenced by Contents.json.
    keep = {"AppIcon-1024.png", "AppIcon-1024-dark.png", "AppIcon-1024-tinted.png", "Contents.json"}
    for old in appiconset.iterdir():
        if old.name not in keep:
            old.unlink()

    launch = XCASSETS / "LaunchImage.imageset"
    sources = {
        "LaunchImage.png": (ART / "splash" / "splash-logo.png", 200),
        "LaunchImage@2x.png": (ART / "splash" / "splash-logo@2x.png", 400),
        "LaunchImage@3x.png": (ART / "splash" / "splash-logo@3x.png", 600),
    }
    for filename, (source, width) in sources.items():
        image = load(source).convert("RGBA")
        height = int(image.size[1] * width / image.size[0] + 0.5)
        save_png(resized(image, (width, height)), launch / filename)


def verify() -> list[str]:
    errors: list[str] = []

    def check(path: Path, size: tuple[int, int] | None = None, mode: str | None = None) -> None:
        if not path.exists():
            errors.append(f"missing {path}")
            return
        image = Image.open(path)
        if size and image.size != size:
            errors.append(f"{path}: size {image.size}, expected {size}")
        if mode and image.mode != mode:
            errors.append(f"{path}: mode {image.mode}, expected {mode}")

    expected = {"mdpi": (48, 108), "hdpi": (72, 162), "xhdpi": (96, 216),
                "xxhdpi": (144, 324), "xxxhdpi": (192, 432)}
    splash_logo = {"mdpi": (200, 69), "hdpi": (300, 104), "xhdpi": (400, 139),
                   "xxhdpi": (600, 208), "xxxhdpi": (800, 277)}
    splash_icon = {"mdpi": 288, "hdpi": 432, "xhdpi": 576, "xxhdpi": 864, "xxxhdpi": 1152}
    for name, (legacy, layer) in expected.items():
        check(RES / f"mipmap-{name}" / "ic_launcher.png", (legacy, legacy), "RGBA")
        check(RES / f"mipmap-{name}" / "ic_launcher_foreground.png", (layer, layer), "RGBA")
        check(RES / f"mipmap-{name}" / "ic_launcher_monochrome.png", (layer, layer), "RGBA")
        check(RES / f"drawable-{name}" / "splash_logo.png", splash_logo[name], "RGBA")
        check(RES / f"drawable-{name}" / "splash_icon.png", (splash_icon[name],) * 2, "RGBA")

    appiconset = XCASSETS / "AppIcon.appiconset"
    check(appiconset / "AppIcon-1024.png", (1024, 1024), "RGB")
    check(appiconset / "AppIcon-1024-dark.png", (1024, 1024), "RGBA")
    check(appiconset / "AppIcon-1024-tinted.png", (1024, 1024))
    if "A" in Image.open(appiconset / "AppIcon-1024.png").getbands():
        errors.append("the iOS any icon has an alpha channel")
    contents = json.loads((appiconset / "Contents.json").read_text(encoding="utf-8"))
    for item in contents["images"]:
        if not (appiconset / item["filename"]).exists():
            errors.append(f"Contents.json references a missing file: {item['filename']}")
    launch = XCASSETS / "LaunchImage.imageset"
    check(launch / "LaunchImage.png", (200, 69))
    check(launch / "LaunchImage@2x.png", (400, 139))
    check(launch / "LaunchImage@3x.png", (600, 208))
    return errors


def main() -> int:
    place_android()
    place_ios()
    errors = verify()
    for error in errors:
        print(f"ERROR: {error}", file=sys.stderr)
    if errors:
        return 1
    print("Release art placed and verified.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
