#!/usr/bin/env python3
"""Bake the opening cutscene's 21 runtime frames from their source artwork."""

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "tools/art/sources/opening"
OUTPUT = ROOT / "assets/upgrade/opening"
SIZE = (640, 360)
SLOTS = ("01", "02", "03a", "03b", "04a", "04b", "05", "06", "07", "08", "09",
         "10", "11", "12", "13", "14a", "14b", "15", "16", "17", "18")
LEGACY_SOURCES = {"03a": "03", "04a": "04", "14a": "14"}


def source_for(slot: str) -> Path:
    source = SOURCE / f"opening_{slot}_raw.png"
    if slot in LEGACY_SOURCES and not source.is_file():
        legacy = SOURCE / f"opening_{LEGACY_SOURCES[slot]}_raw.png"
        if legacy.is_file():
            return legacy
    return source


def placeholder(slot: str) -> Image.Image:
    frame = Image.new("RGB", SIZE, "#242b39")
    draw = ImageDraw.Draw(frame)
    draw.text((320, 167), f"OPENING  {slot.upper()}", fill="#dae1ee", anchor="mm", font_size=24)
    draw.text((320, 200), "PLACEHOLDER", fill="#aab5c8", anchor="mm", font_size=13)
    return frame


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Verify the baked PNGs")
    mode.add_argument("--placeholders", action="store_true", help="Fill missing source slots")
    args = parser.parse_args()

    if not args.check:
        OUTPUT.mkdir(parents=True, exist_ok=True)
    errors = []
    placeholders = 0
    for slot in SLOTS:
        target = OUTPUT / f"opening_{slot}.png"
        try:
            if args.check:
                with Image.open(target) as frame:
                    if frame.format != "PNG" or frame.size != SIZE:
                        raise ValueError(f"expected a {SIZE[0]}x{SIZE[1]} PNG, got {frame.format} {frame.size}")
                    frame.verify()
                continue

            source = source_for(slot)
            if args.placeholders and not source.is_file():
                frame = placeholder(slot)
                placeholders += 1
            else:
                with Image.open(source) as raw:
                    color_mode = "RGBA" if "A" in raw.getbands() or "transparency" in raw.info else "RGB"
                    frame = ImageOps.fit(raw.convert(color_mode), SIZE, Image.Resampling.NEAREST)
            frame.save(target, optimize=True)
        except (OSError, SyntaxError, ValueError) as error:
            errors.append(f"{target.name}: {error}")

    if errors:
        parser.exit(1, "\n".join(errors) + "\n")
    if args.check:
        print(f"Verified {len(SLOTS)} opening frames at {SIZE[0]}x{SIZE[1]}")
    else:
        print(f"Baked {len(SLOTS)} opening frames ({placeholders} placeholders)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
