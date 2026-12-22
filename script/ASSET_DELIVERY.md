# ForgeSpark asset delivery

Approved PNG artwork and TTF fonts remain immutable source masters in the repository. Public templates use additive Character delivery PNGs that are pixel-identical to the masters, plus responsive AVIF sizes with PNG fallback. Character social previews use the full-size pixel-identical delivery PNG. Meme files and their public paths are unchanged.

The header uses 480 px AVIF wordmarks with 480 px PNG fallbacks. The original wordmark masters and TTF masters stay in source control but are excluded from the generated public site. Font license notices remain public.

## Rebuild derivatives

Use Python 3.11 or later and install the pinned build-only tools:

```sh
python3 -m venv .venv-assets
. .venv-assets/bin/activate
python -m pip install -r script/requirements-assets.txt
python script/build_delivery_assets.py
```

The generator verifies SHA-256 hashes for every input master before writing. It writes only under `assets/images/delivery/` and `assets/fonts/*.woff2`; it never edits source masters. Character full-size PNGs are lossless, pixel-identical delivery copies. Character AVIFs are full-frame image encodes at 320, 640, and 900 px wide. They preserve alpha and use no crop. The fonts are converted without subsetting; their Unicode cmap codepoint coverage is checked against the full approved TTF.

The shared head also removes a failed AVIF `<source>` so the same `<picture>` can use its PNG `<img>` fallback when a supported AVIF URL cannot be fetched. Browsers without AVIF support select the PNG directly without running that recovery path.

## Qualification

After `bundle exec jekyll build`, run:

```sh
python script/validate_delivery_assets.py
```

The validator checks source hashes, derivative dimensions and formats, font cmap coverage, generated responsive references, alt attributes, omitted delivery-only masters, and reference-only leakage. Existing Ruby site validators remain required.

There are no meme derivatives because their embedded text is already at suitable dimensions and keeping the approved PNG avoids text degradation. Social metadata remains on the original high-resolution PNG assets; in-page variants do not become social-preview assets.
