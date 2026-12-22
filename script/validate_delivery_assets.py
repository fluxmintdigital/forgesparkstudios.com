#!/usr/bin/env python3
"""Validate public delivery derivatives, references, and approved-master hashes."""

from __future__ import annotations

import hashlib
import html.parser
import json
import re
import sys
from pathlib import Path

from PIL import Image
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[1]
SITE = ROOT / "_site"
sys.path.insert(0, str(ROOT / "script"))
from build_delivery_assets import (  # noqa: E402
    BRAND_SOURCES,
    CHARACTER_SOURCES,
    FONT_SOURCES,
    WIDTHS,
    digest,
)

errors: list[str] = []


class References(html.parser.HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.images: list[tuple[str, str | None, str | None]] = []
        self.sources: list[str] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        values = dict(attrs)
        if tag == "img":
            self.images.append((values.get("src", "") or "", values.get("alt"), values.get("data-asset-id")))
        if tag == "source":
            self.sources.extend(re.findall(r"([^\s,]+)\s+\d+w", values.get("srcset", "") or ""))


def check_master_hashes() -> None:
    for stem, (character, expected) in CHARACTER_SOURCES.items():
        path = ROOT / "assets/images/characters" / f"{stem}.png"
        if not path.is_file() or digest(path) != expected:
            errors.append(f"Character master changed or missing: {path.relative_to(ROOT)}")
    for stem, expected in BRAND_SOURCES.items():
        path = ROOT / "assets/images/brand" / f"{stem}.png"
        if not path.is_file() or digest(path) != expected:
            errors.append(f"Brand master changed or missing: {path.relative_to(ROOT)}")
    for stem, expected in FONT_SOURCES.items():
        path = ROOT / "assets/fonts" / f"{stem}.ttf"
        if not path.is_file() or digest(path) != expected:
            errors.append(f"Font master changed or missing: {path.relative_to(ROOT)}")


def check_derivative_images() -> None:
    expected_characters = {
        f"{stem}-{width}.avif" for stem in CHARACTER_SOURCES for width in WIDTHS
    } | {f"{stem}-full.png" for stem in CHARACTER_SOURCES}
    actual_characters = {path.name for path in (ROOT / "assets/images/delivery/characters").glob("*") if path.is_file()}
    if actual_characters != expected_characters:
        errors.append("Character delivery directory contains missing or unnecessary variants")
    expected_brand = {f"{stem}-480.{suffix}" for stem in BRAND_SOURCES for suffix in ("png", "avif")}
    actual_brand = {path.name for path in (ROOT / "assets/images/delivery/brand").glob("*") if path.is_file()}
    if actual_brand != expected_brand:
        errors.append("Brand delivery directory contains missing or unnecessary variants")
    for stem in CHARACTER_SOURCES:
        source = Image.open(ROOT / "assets/images/characters" / f"{stem}.png")
        full_path = ROOT / "assets/images/delivery/characters" / f"{stem}-full.png"
        if not full_path.is_file():
            errors.append(f"Missing full-size Character PNG delivery derivative: {full_path.relative_to(ROOT)}")
        else:
            with Image.open(full_path) as full_image:
                if full_image.format != "PNG" or full_image.size != source.size or full_image.convert("RGBA").tobytes() != source.convert("RGBA").tobytes():
                    errors.append(f"Full-size Character delivery PNG is not pixel-identical to its master: {full_path.relative_to(ROOT)}")
        for width in WIDTHS:
            path = ROOT / "assets/images/delivery/characters" / f"{stem}-{width}.avif"
            if not path.is_file():
                errors.append(f"Missing Character derivative: {path.relative_to(ROOT)}")
                continue
            with Image.open(path) as image:
                expected_height = round(source.height * width / source.width)
                if image.format != "AVIF" or image.size != (width, expected_height):
                    errors.append(f"Unexpected Character derivative format/dimensions: {path.relative_to(ROOT)}")
    for stem in BRAND_SOURCES:
        for suffix, fmt in (("png", "PNG"), ("avif", "AVIF")):
            path = ROOT / "assets/images/delivery/brand" / f"{stem}-480.{suffix}"
            if not path.is_file():
                errors.append(f"Missing brand derivative: {path.relative_to(ROOT)}")
                continue
            with Image.open(path) as image:
                if image.format != fmt or image.width != 480:
                    errors.append(f"Unexpected brand derivative format/dimensions: {path.relative_to(ROOT)}")


def check_fonts() -> None:
    for stem in FONT_SOURCES:
        source_path = ROOT / "assets/fonts" / f"{stem}.ttf"
        output_path = ROOT / "assets/fonts" / f"{stem}.woff2"
        if not output_path.is_file():
            errors.append(f"Missing WOFF2: {output_path.relative_to(ROOT)}")
            continue
        source = TTFont(source_path)
        output = TTFont(output_path)
        if set(source.getBestCmap() or {}) != set(output.getBestCmap() or {}):
            errors.append(f"WOFF2 glyph coverage differs from full source: {stem}")
        if output.flavor != "woff2":
            errors.append(f"Invalid WOFF2 container: {stem}")


def check_public_build() -> tuple[int, int, int]:
    if not SITE.is_dir():
        errors.append("_site is missing; run bundle exec jekyll build first")
        return 0, 0, 0
    for forbidden in (
        "assets/images/characters/FS_WEB_CHAR_COCO_HERO_CUTOUT_APPROVED.png",
        "assets/images/characters/FS_WEB_CHAR_FREYA_HERO_CUTOUT_APPROVED.png",
        "assets/images/characters/FS_WEB_CHAR_IZZY_HERO_CUTOUT_APPROVED.png",
        "assets/images/characters/FS_WEB_CHAR_KIWI_HERO_CUTOUT_APPROVED.png",
        "assets/images/characters/FS_WEB_CHAR_LUCKY_HERO_CUTOUT_APPROVED.png",
        "assets/images/brand/FS_BRAND_HORIZONTAL_FULLCOLOR_LIGHT.png",
        "assets/images/brand/FS_BRAND_HORIZONTAL_REVERSE_DARK.png",
        "assets/fonts/Anton-Regular.ttf",
        "assets/fonts/Montserrat.ttf",
    ):
        if (SITE / forbidden).exists():
            errors.append(f"Original delivery-only master was emitted publicly: {forbidden}")
    if (SITE / "assets/images/references").exists():
        errors.append("Reference-only images leaked into the public build")
    home_html = (SITE / "index.html").read_text(encoding="utf-8")
    if 'document.addEventListener("error"' not in home_html or "avifSource.remove()" not in home_html:
        errors.append("Public pages must retain the AVIF request-failure PNG fallback")
    for file in SITE.rglob("*.html"):
        parser = References()
        parser.feed(file.read_text(encoding="utf-8"))
        for src, alt, _asset_id in parser.images:
            if alt is None:
                errors.append(f"{file.relative_to(SITE)}: img missing alt attribute")
            if not src:
                errors.append(f"{file.relative_to(SITE)}: img missing src")
            elif src.startswith("/") and not (SITE / src.lstrip("/")).is_file():
                errors.append(f"{file.relative_to(SITE)}: broken image {src}")
        for src in parser.sources:
            if src.startswith("/") and not (SITE / src.lstrip("/")).is_file():
                errors.append(f"{file.relative_to(SITE)}: broken responsive source {src}")
    files = [path for path in (SITE / "assets").rglob("*") if path.is_file()]
    total = sum(path.stat().st_size for path in files)
    images = sum(path.stat().st_size for path in files if "/images/" in str(path))
    fonts = sum(path.stat().st_size for path in files if "/fonts/" in str(path))
    return total, images, fonts


check_master_hashes()
check_derivative_images()
check_fonts()
total_bytes, image_bytes, font_bytes = check_public_build()
if errors:
    raise SystemExit("\n".join(dict.fromkeys(errors)))
print(f"Delivery assets valid; public assets: {total_bytes:,} bytes; images: {image_bytes:,}; fonts: {font_bytes:,}.")
