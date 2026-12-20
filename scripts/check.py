#!/usr/bin/env python3
"""Repo checks for emruz-brand. Standard library only.

  python3 scripts/check.py [ROOT]

1. Every *.json parses (brand.json, shared.json and any other).
2. Every *.svg is well-formed XML and carries no editor metadata.
3. Every asset path in products/<p>/brand.json and products/<p>/**/*.md
   exists under products/<p>/, and every asset path in the root README.md and
   shared.json exists, resolved from the repo root (products/<p>/assets/...).
   In README.md a ./ prefix, a github.com or raw.githubusercontent.com link
   into Emruz/emruz-brand, or vendor/emruz-brand/ before the path is allowed;
   shared.json is checked as its parsed string values.
4. Committed images carry no metadata: PNG text, time and EXIF chunks,
   JPEG EXIF/XMP/IPTC segments, SVG <metadata> or editor attributes, and no
   C2PA (content credentials) manifest: PNG caBX chunks, JPEG APP11 (JUMBF)
   segments, or any c2pa namespace, prefix or element in an SVG.
   Image types it can't inspect fail rather than pass unchecked.

Files are those git tracks plus untracked ones not ignored, so a new file is
checked before it is committed. Exit 1 on any failure.
"""
import json
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

IMAGE_EXT = {".png", ".jpg", ".jpeg", ".svg", ".gif", ".webp", ".ico", ".tif", ".tiff", ".heic", ".avif", ".bmp"}
ASSET_TAIL = r"assets/[A-Za-z0-9_./-]*[A-Za-z0-9_-]\.(?:png|jpe?g|svg|gif|webp|ico|pdf|woff2?|ttf|otf)\b"
ASSET_RE = re.compile(ASSET_TAIL, re.I)
# Root files name assets from the repo root, so take the whole path token,
# including any products/<p>/ prefix. A ./ prefix, a link into this repo on
# GitHub (the ref may hold slashes, as in a branch name) or a consumer's
# vendor/emruz-brand/ path may come before it; the "path" group is the part
# checked from the repo root.
ROOT_PREFIX = (
    r"(?:\./"
    r"|https?://(?:www\.)?github\.com/Emruz/emruz-brand/(?:blob|raw)/[^\s()\[\]<>\"']+?/"
    r"|https?://raw\.githubusercontent\.com/Emruz/emruz-brand/[^\s()\[\]<>\"']+?/"
    r"|vendor/emruz-brand/)"
)
ROOT_ASSET_RE = re.compile(
    r"(?<![A-Za-z0-9_./-])" + ROOT_PREFIX + r"?(?P<path>(?:products/[A-Za-z0-9_-]+/)?" + ASSET_TAIL + r")", re.I
)
ROOT_ASSET_FILES = ("README.md", "shared.json")
PNG_SIG = b"\x89PNG\r\n\x1a\n"
PNG_META = {b"tEXt", b"zTXt", b"iTXt", b"tIME", b"eXIf", b"caBX"}
SVG_EDITOR_NS = ("inkscape", "sodipodi", "adobe", "sketch", "figma", "illustrator")


def files(root):
    out = subprocess.run(
        ["git", "-c", "core.fsmonitor=", "-C", root, "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        check=True, capture_output=True,
    ).stdout.decode()
    return sorted(p for p in out.split("\0") if p and os.path.isfile(os.path.join(root, p)))


def png_meta(data):
    if not data.startswith(PNG_SIG):
        return ["not a PNG"]
    found, i = [], 8
    while i + 8 <= len(data):
        length = int.from_bytes(data[i:i + 4], "big")
        kind = data[i + 4:i + 8]
        if kind in PNG_META:
            found.append(kind.decode())
        if kind == b"IEND":
            break
        i += 12 + length
    else:
        found.append("truncated (no IEND)")
    return found


def jpeg_meta(data):
    if not data.startswith(b"\xff\xd8"):
        return ["not a JPEG"]
    found, i = [], 2
    while i < len(data) and data[i] == 0xFF:
        # Any number of 0xFF fill bytes may come before a marker.
        while i + 1 < len(data) and data[i + 1] == 0xFF:
            i += 1
        if i + 4 > len(data):
            break
        marker = data[i + 1]
        if marker in (0xD9, 0xDA):
            break
        length = int.from_bytes(data[i + 2:i + 4], "big")
        if marker == 0xE1:
            found.append("APP1 (EXIF/XMP)")
        elif marker == 0xEB:
            found.append("APP11 (JUMBF/C2PA)")
        elif marker == 0xED:
            found.append("APP13 (IPTC)")
        elif marker == 0xFE:
            found.append("COM")
        i += 2 + length
    return found


def svg_meta(text):
    found = []
    if re.search(r"<(?:[A-Za-z0-9_-]+:)?metadata\b", text):
        found.append("<metadata>")
    for ns in SVG_EDITOR_NS:
        if re.search(r"xmlns:" + ns + r"\b|\b" + ns + r":", text, re.I):
            found.append(ns + " attributes")
    # C2PA manifests sit in a c2pa namespace (http://c2pa.org/...) under any
    # prefix, so any mention of c2pa fails, inside <metadata> or not.
    if re.search(r"c2pa", text, re.I):
        found.append("C2PA manifest (c2pa)")
    return found


def json_strings(value):
    """Every string value in parsed JSON, so escaped slashes (\\/) are decoded."""
    if isinstance(value, str):
        yield value
    elif isinstance(value, dict):
        for v in value.values():
            yield from json_strings(v)
    elif isinstance(value, list):
        for v in value:
            yield from json_strings(v)


def root_asset_refs(p, text):
    """(ref, path) pairs for asset paths in a root file. JSON is checked as its
    parsed strings, not raw text; JSON that doesn't parse is reported elsewhere."""
    if p.endswith(".json"):
        try:
            texts = list(json_strings(json.loads(text)))
        except ValueError:
            return []
    else:
        texts = [text]
    return sorted({(m.group(0), m.group("path")) for t in texts for m in ROOT_ASSET_RE.finditer(t)})


def main(root):
    errors = []
    tracked = files(root)

    for p in tracked:
        full = os.path.join(root, p)
        ext = os.path.splitext(p)[1].lower()
        if ext == ".json":
            try:
                with open(full, encoding="utf-8") as f:
                    json.load(f)
            except (ValueError, UnicodeDecodeError) as e:
                errors.append(f"{p}: invalid JSON: {e}")
        if ext not in IMAGE_EXT:
            continue
        with open(full, "rb") as f:
            data = f.read()
        if ext == ".svg":
            try:
                ET.fromstring(data)
            except ET.ParseError as e:
                errors.append(f"{p}: SVG is not well-formed XML: {e}")
            meta = svg_meta(data.decode("utf-8", "replace"))
        elif ext == ".png":
            meta = png_meta(data)
        elif ext in (".jpg", ".jpeg"):
            meta = jpeg_meta(data)
        else:
            meta = [f"{ext} can't be checked for metadata; strip it and add a check"]
        if meta:
            errors.append(f"{p}: image metadata: {', '.join(meta)}")

    products = os.path.join(root, "products")
    if os.path.isdir(products):
        for prod in sorted(os.listdir(products)):
            base = os.path.join("products", prod)
            if not os.path.isdir(os.path.join(root, base)):
                continue
            for p in tracked:
                if not p.startswith(base + "/"):
                    continue
                if not (p.endswith(".md") or p == base + "/brand.json"):
                    continue
                with open(os.path.join(root, p), encoding="utf-8", errors="replace") as f:
                    text = f.read()
                for ref in sorted(set(m.group(0) for m in ASSET_RE.finditer(text))):
                    target = os.path.normpath(os.path.join(base, ref))
                    if not target.startswith(base + os.sep) or not os.path.isfile(os.path.join(root, target)):
                        errors.append(f"{p}: asset path {ref} not found at {target}")

    for p in ROOT_ASSET_FILES:
        if p not in tracked:
            continue
        with open(os.path.join(root, p), encoding="utf-8", errors="replace") as f:
            text = f.read()
        for ref, path in root_asset_refs(p, text):
            target = os.path.normpath(path)
            if target.startswith(os.pardir) or os.path.isabs(target) or not os.path.isfile(os.path.join(root, target)):
                errors.append(f"{p}: asset path {ref} not found at {target}")

    for e in errors:
        print(f"check: {e}", file=sys.stderr)
    print(f"check: {len(tracked)} files, {len(errors)} problem(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), ".."))))
