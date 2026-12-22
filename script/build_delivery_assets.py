#!/usr/bin/env python3
"""Generate additive ForgeSpark delivery derivatives from verified masters."""

from __future__ import annotations

import hashlib
import tempfile
from pathlib import Path

from PIL import Image, features
from fontTools.ttLib import TTFont
from fontTools.ttLib.woff2 import compress

ROOT = Path(__file__).resolve().parents[1]
CHARACTER_SOURCES = {
    "FS_WEB_CHAR_COCO_HERO_CUTOUT_APPROVED": ("COCO", "da6e9a1b01c7cc6f716ba09c17d041e9432012387e1c81810caf0933ac582dfa"),
    "FS_WEB_CHAR_FREYA_HERO_CUTOUT_APPROVED": ("FREYA", "d4c539a806f5f789bbd85404ca8e2319c18586c29d2cea90f4bd2d09e9422ec3"),
    "FS_WEB_CHAR_IZZY_HERO_CUTOUT_APPROVED": ("IZZY", "86e1deb846966ab53f1f0673553964be6ba659e580bab5e92aad7601b45cb3a4"),
    "FS_WEB_CHAR_KIWI_HERO_CUTOUT_APPROVED": ("KIWI", "91ce8dff4e0008709a003cd2615585a33e6e28108e2c761766d627061beea3e1"),
    "FS_WEB_CHAR_LUCKY_HERO_CUTOUT_APPROVED": ("LUCKY", "d0d0fe74decffaf9305d82f732d6a255122087c4c290b331cd50aef1215d99da"),
}
BRAND_SOURCES = {
    "FS_BRAND_HORIZONTAL_FULLCOLOR_LIGHT": "ac460f2510207e7e120c973806cc206579ffc8665150208591f47273194b7def",
    "FS_BRAND_HORIZONTAL_REVERSE_DARK": "6660876eaeee2ba6db0ce4fbf8df2283c7288c00d5651b0e66128a90aaaa7337",
}
FONT_SOURCES = {
    "Anton-Regular": "a4ba3a92350ebb031da0cb47630ac49eb265082ca1bc0450442f4a83ab947cab",
    "Montserrat": "0f7b311b2f3279e4eef9b2f968bcdbab6e28f4daeb1f049f4f278a902bcd82f7",
}
WIDTHS = (320, 640, 900)


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def verify_sources() -> None:
    for stem, (character, expected) in CHARACTER_SOURCES.items():
        source = ROOT / "assets/images/characters" / f"{stem}.png"
        if not source.is_file() or digest(source) != expected:
            raise RuntimeError(f"Approved Character master changed or is missing: {source.relative_to(ROOT)}")
    for stem, expected in BRAND_SOURCES.items():
        source = ROOT / "assets/images/brand" / f"{stem}.png"
        if not source.is_file() or digest(source) != expected:
            raise RuntimeError(f"Approved brand master changed or is missing: {source.relative_to(ROOT)}")
    for stem, expected in FONT_SOURCES.items():
        source = ROOT / "assets/fonts" / f"{stem}.ttf"
        if not source.is_file() or digest(source) != expected:
            raise RuntimeError(f"Approved font master changed or is missing: {source.relative_to(ROOT)}")


def write_image(image: Image.Image, destination: Path, format_name: str, **options: object) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=destination.parent, suffix=destination.suffix, delete=False) as temp:
        temp_path = Path(temp.name)
    try:
        image.save(temp_path, format=format_name, **options)
        temp_path.replace(destination)
    finally:
        temp_path.unlink(missing_ok=True)


def make_character_derivatives() -> None:
    if not features.check("avif"):
        raise RuntimeError("Pillow's AVIF encoder is unavailable; install script/requirements-assets.txt")
    destination_dir = ROOT / "assets/images/delivery/characters"
    for stem in CHARACTER_SOURCES:
        with Image.open(ROOT / "assets/images/characters" / f"{stem}.png") as source:
            original = source.convert("RGBA")
            full_png = destination_dir / f"{stem}-full.png"
            write_image(original, full_png, "PNG", optimize=True)
            for width in WIDTHS:
                image = original.copy()
                height = round(image.height * width / image.width)
                image = image.resize((width, height), Image.Resampling.LANCZOS)
                write_image(image, destination_dir / f"{stem}-{width}.avif", "AVIF", quality=62, speed=6)


def make_brand_derivatives() -> None:
    destination_dir = ROOT / "assets/images/delivery/brand"
    for stem in BRAND_SOURCES:
        with Image.open(ROOT / "assets/images/brand" / f"{stem}.png") as source:
            image = source.convert("RGBA")
            width = 480
            height = round(image.height * width / image.width)
            image = image.resize((width, height), Image.Resampling.LANCZOS)
            write_image(image, destination_dir / f"{stem}-480.png", "PNG", optimize=True)
            if features.check("avif"):
                write_image(image, destination_dir / f"{stem}-480.avif", "AVIF", quality=82, speed=6)


def make_font_derivatives() -> None:
    for stem in FONT_SOURCES:
        source = ROOT / "assets/fonts" / f"{stem}.ttf"
        destination = ROOT / "assets/fonts" / f"{stem}.woff2"
        destination.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=destination.parent, suffix=".woff2", delete=False) as temp:
            temp_path = Path(temp.name)
        try:
            compress(str(source), str(temp_path))
            temp_path.replace(destination)
        finally:
            temp_path.unlink(missing_ok=True)
        source_font = TTFont(source)
        public_font = TTFont(destination)
        source_chars = set(source_font.getBestCmap() or {})
        public_chars = set(public_font.getBestCmap() or {})
        if source_chars != public_chars:
            raise RuntimeError(f"WOFF2 character coverage differs from approved source: {stem}")


def main() -> None:
    verify_sources()
    make_character_derivatives()
    make_brand_derivatives()
    make_font_derivatives()
    print("Generated 5 lossless full-size Character PNGs, 15 Character AVIFs, 4 header-logo delivery files, and 2 full-coverage WOFF2 fonts.")


if __name__ == "__main__":
    main()
