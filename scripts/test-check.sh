#!/usr/bin/env bash
# Self-test for scripts/check.py: a clean fixture repo passes, and each broken
# fixture (bad JSON, malformed SVG, missing asset, image metadata, C2PA
# manifests, uncheckable image type) must fail. Asset paths are checked in product docs and brand.json
# and in the root README.md (also after ./, repo links and vendor/emruz-brand/)
# and shared.json (as parsed strings, so escaped slashes are decoded).
#   scripts/test-check.sh
set -euo pipefail
cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
CHECK="$PWD/scripts/check.py"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT INT TERM
pass=0
fail=0

# Minimal PNG: signature, IHDR, IDAT, IEND (CRCs are not checked by check.py).
png() { # file, optional extra chunk type
  python3 - "$1" "${2:-}" <<'PY'
import sys, struct, zlib
def chunk(t, d=b""):
    return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
out = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 1, 1, 8, 0, 0, 0, 0))
if sys.argv[2]:
    out += chunk(sys.argv[2].encode(), b"Software\x00fixture")
out += chunk(b"IDAT", zlib.compress(b"\x00\x00")) + chunk(b"IEND")
open(sys.argv[1], "wb").write(out)
PY
}

fixture() { # dir: a clean product repo
  mkdir -p "$1/products/demo/assets"
  git -C "$1" init -q
  printf '{"assistant_name": "Test"}\n' >"$1/shared.json"
  printf '{"logo": {"on_light": "assets/logo.png", "on_dark": ""}}\n' >"$1/products/demo/brand.json"
  printf 'Logo: assets/logo.png and assets/mark.svg.\n' >"$1/products/demo/style-guide.md"
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"><rect width="1" height="1"/></svg>\n' >"$1/products/demo/assets/mark.svg"
  png "$1/products/demo/assets/logo.png"
}

expect() { # want(0|1), name, dir
  local got=0
  python3 "$CHECK" "$3" >"$TMP/out" 2>&1 || got=1
  if [ "$got" = "$1" ]; then
    pass=$((pass + 1)); echo "ok   $2"
  else
    fail=$((fail + 1)); echo "FAIL $2 (exit $got, wanted $1)"; sed 's/^/     /' "$TMP/out"
  fi
}

case_dir() { local d="$TMP/$1"; fixture "$d"; printf '%s' "$d"; }

d="$(case_dir clean)"; expect 0 "clean fixture passes" "$d"
d="$(case_dir badjson)"; printf '{"a": }\n' >"$d/shared.json"; expect 1 "invalid shared.json fails" "$d"
d="$(case_dir badbrand)"; printf '{"logo": \n' >"$d/products/demo/brand.json"; expect 1 "invalid brand.json fails" "$d"
d="$(case_dir badsvg)"; printf '<svg xmlns="http://www.w3.org/2000/svg"><rect>\n' >"$d/products/demo/assets/mark.svg"; expect 1 "malformed SVG fails" "$d"
d="$(case_dir svgmeta)"; printf '<svg xmlns="http://www.w3.org/2000/svg"><metadata>x</metadata></svg>\n' >"$d/products/demo/assets/mark.svg"; expect 1 "SVG <metadata> fails" "$d"
d="$(case_dir svgink)"; printf '<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" inkscape:version="1"/>\n' >"$d/products/demo/assets/mark.svg"; expect 1 "SVG editor attributes fail" "$d"
d="$(case_dir missingjson)"; rm "$d/products/demo/assets/logo.png"; printf 'Logo only.\n' >"$d/products/demo/style-guide.md"; expect 1 "missing asset in brand.json fails" "$d"
d="$(case_dir missingmd)"; printf 'See assets/gone.svg\n' >>"$d/products/demo/style-guide.md"; expect 1 "missing asset in a doc fails" "$d"
d="$(case_dir escape)"; printf 'See assets/../../other/assets/x.png\n' >>"$d/products/demo/style-guide.md"; mkdir -p "$d/products/other/assets"; png "$d/products/other/assets/x.png"; expect 1 "asset path leaving the product folder fails" "$d"
d="$(case_dir pngtext)"; png "$d/products/demo/assets/logo.png" tEXt; expect 1 "PNG tEXt chunk fails" "$d"
d="$(case_dir pngexif)"; png "$d/products/demo/assets/logo.png" eXIf; expect 1 "PNG eXIf chunk fails" "$d"
d="$(case_dir pngtime)"; png "$d/products/demo/assets/logo.png" tIME; expect 1 "PNG tIME chunk fails" "$d"
d="$(case_dir jpegexif)"; printf '\xff\xd8\xff\xe1\x00\x04ab\xff\xd9' >"$d/products/demo/assets/photo.jpg"; expect 1 "JPEG EXIF segment fails" "$d"
d="$(case_dir jpegfill)"; printf '\xff\xd8\xff\xdb\x00\x04ab\xff\xff\xff\xe1\x00\x04ab\xff\xd9' >"$d/products/demo/assets/photo.jpg"; expect 1 "JPEG EXIF segment after 0xFF fill bytes fails" "$d"
d="$(case_dir jpegfillclean)"; printf '\xff\xd8\xff\xff\xdb\x00\x04ab\xff\xd9' >"$d/products/demo/assets/photo.jpg"; expect 0 "JPEG with fill bytes and no metadata passes" "$d"
d="$(case_dir jpegclean)"; printf '\xff\xd8\xff\xdb\x00\x04ab\xff\xd9' >"$d/products/demo/assets/photo.jpg"; expect 0 "JPEG without metadata passes" "$d"
d="$(case_dir pngcabx)"; png "$d/products/demo/assets/logo.png" caBX; expect 1 "PNG caBX (C2PA) chunk fails" "$d"
d="$(case_dir jpegapp11)"; printf '\xff\xd8\xff\xeb\x00\x06JP\x00\x00\xff\xd9' >"$d/products/demo/assets/photo.jpg"; expect 1 "JPEG APP11 (JUMBF/C2PA) segment fails" "$d"
d="$(case_dir jpegfillapp11)"; printf '\xff\xd8\xff\xdb\x00\x04ab\xff\xff\xeb\x00\x06JP\x00\x00\xff\xd9' >"$d/products/demo/assets/photo.jpg"; expect 1 "JPEG APP11 segment after 0xFF fill bytes fails" "$d"
d="$(case_dir svgc2pa)"; printf '<svg xmlns="http://www.w3.org/2000/svg" xmlns:c2pa="http://c2pa.org/manifest"><c2pa:manifest>AAAA</c2pa:manifest></svg>\n' >"$d/products/demo/assets/mark.svg"; expect 1 "SVG c2pa namespace and element fail" "$d"
d="$(case_dir svgc2paprefix)"; printf '<svg xmlns="http://www.w3.org/2000/svg" xmlns:cr="http://c2pa.org/manifest"><cr:manifest>AAAA</cr:manifest></svg>\n' >"$d/products/demo/assets/mark.svg"; expect 1 "SVG c2pa namespace under another prefix fails" "$d"
d="$(case_dir svgc2padefault)"; printf '<svg xmlns="http://www.w3.org/2000/svg"><manifest xmlns="http://c2pa.org/manifest">AAAA</manifest></svg>\n' >"$d/products/demo/assets/mark.svg"; expect 1 "SVG element in a default c2pa namespace fails" "$d"
d="$(case_dir rootok)"; printf 'Logo: products/demo/assets/logo.png\n' >"$d/README.md"; printf '{"logo": "products/demo/assets/mark.svg"}\n' >"$d/shared.json"; expect 0 "existing asset paths in README.md and shared.json pass" "$d"
d="$(case_dir readmemissing)"; printf 'Logo: products/demo/assets/gone.png\n' >"$d/README.md"; expect 1 "missing asset in README.md fails" "$d"
d="$(case_dir readmebare)"; printf 'Logo: assets/logo.png\n' >"$d/README.md"; expect 1 "README.md asset path not under products/ fails" "$d"
d="$(case_dir sharedmissing)"; printf '{"logo": "products/demo/assets/gone.svg"}\n' >"$d/shared.json"; expect 1 "missing asset in shared.json fails" "$d"
d="$(case_dir sharedescape)"; printf '{"logo": "products/demo/assets/../../../../x.png"}\n' >"$d/shared.json"; expect 1 "shared.json asset path leaving the repo fails" "$d"
d="$(case_dir rootforms)"; printf 'Logo: ./products/demo/assets/logo.png, https://github.com/Emruz/emruz-brand/blob/main/products/demo/assets/mark.svg, https://www.github.com/Emruz/emruz-brand/blob/fix/20-x/products/demo/assets/logo.png, https://raw.githubusercontent.com/Emruz/emruz-brand/v26.12.13/products/demo/assets/logo.png and vendor/emruz-brand/products/demo/assets/mark.svg\n' >"$d/README.md"; printf '{"logo": "products\\/demo\\/assets\\/mark.svg", "more": ["products/demo/assets/logo.png"]}\n' >"$d/shared.json"; expect 0 "existing asset paths after ./, repo URLs, vendor/emruz-brand/ and in escaped JSON pass" "$d"
d="$(case_dir readmedot)"; printf 'Logo: ./products/demo/assets/gone.png\n' >"$d/README.md"; expect 1 "missing asset after ./ in README.md fails" "$d"
d="$(case_dir readmeblob)"; printf 'Logo: [x](https://github.com/Emruz/emruz-brand/blob/main/products/demo/assets/gone.png)\n' >"$d/README.md"; expect 1 "missing asset in a github.com blob link in README.md fails" "$d"
d="$(case_dir readmeslashref)"; printf 'Logo: https://github.com/Emruz/emruz-brand/blob/fix/20-x/products/demo/assets/gone.png\n' >"$d/README.md"; expect 1 "missing asset in a github.com link whose ref holds a slash fails" "$d"
d="$(case_dir readmewww)"; printf 'Logo: https://www.github.com/Emruz/emruz-brand/blob/main/products/demo/assets/gone.png\n' >"$d/README.md"; expect 1 "missing asset in a www.github.com link in README.md fails" "$d"
d="$(case_dir readmeraw)"; printf 'Logo: https://raw.githubusercontent.com/Emruz/emruz-brand/v26.12.13/products/demo/assets/gone.png\n' >"$d/README.md"; expect 1 "missing asset in a raw.githubusercontent.com link in README.md fails" "$d"
d="$(case_dir readmevendor)"; printf 'Logo: vendor/emruz-brand/products/demo/assets/gone.png\n' >"$d/README.md"; expect 1 "missing asset after vendor/emruz-brand/ in README.md fails" "$d"
d="$(case_dir sharedjsonesc)"; printf '{"logo": "products\\/demo\\/assets\\/gone.svg"}\n' >"$d/shared.json"; expect 1 "missing asset with JSON-escaped slashes in shared.json fails" "$d"
d="$(case_dir sharednested)"; printf '{"a": {"b": ["products/demo/assets/gone.png"]}}\n' >"$d/shared.json"; expect 1 "missing asset in a nested shared.json value fails" "$d"
d="$(case_dir webp)"; printf 'RIFF' >"$d/products/demo/assets/x.webp"; expect 1 "uncheckable image type fails" "$d"
d="$(case_dir ignored)"; printf 'x.webp\n' >"$d/.gitignore"; printf 'RIFF' >"$d/x.webp"; expect 0 "git-ignored files are skipped" "$d"

echo "check.py self-test: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
