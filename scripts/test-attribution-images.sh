#!/usr/bin/env bash
# Proves attribution_check.py refuses images and documents with metadata, in
# each way it is run: binaries FILE (the shared check kits run on their own
# output, outside any repo), binaries over a repo's tracked files (validate.sh
# and the ship), and staged (the pre-commit hook, reading the index).
#   scripts/test-attribution-images.sh
# Needs git and python3, and make_fixtures.py beside attribution_check.py.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
CHECK="$HERE/attribution_check.py"
FIX="$HERE/make_fixtures.py"
[ -f "$CHECK" ] || { echo "attribution_check.py not found next to $0"; exit 1; }
[ -f "$FIX" ] || { echo "make_fixtures.py not found next to $0"; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "python3 isn't installed"; exit 1; }

work="$(mktemp -d)" || { echo "could not make a temp folder"; exit 1; }
trap 'rm -rf -- "$work"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

python3 "$FIX" "$work/fx"
failures=0
cases=0

g() {
  local d="$1"; shift
  git -C "$d" -c core.hooksPath=/dev/null -c core.fsmonitor= -c user.name=t -c user.email=t@example.invalid "$@"
}

# check LABEL WANT_EXIT: reads the run's output from $out and exit from $rc
check() {
  cases=$((cases + 1))
  if [ "$rc" != "$2" ]; then
    echo "FAIL $1: exit $rc, wanted $2"; printf '%s\n' "$out" | head -4 | sed 's/^/    /'; failures=$((failures + 1))
  else
    echo "ok   $1"
  fi
}

set +e
# Shared check, outside any repo
mkdir -p "$work/out"
for f in "$work"/fx/*; do
  name="${f##*/}"
  cp -- "$f" "$work/out/$name"
  out="$(cd "$work/out" && python3 "$CHECK" binaries "$name" 2>&1)"; rc=$?
  case "$name" in
    bad-*) check "shared check refuses $name" 1 ;;
    *) check "shared check passes $name" 0 ;;
  esac
done

out="$(cd "$work/out" && python3 "$CHECK" binaries bad-corrupt.docx 2>&1)"; rc=$?
cases=$((cases + 1))
if grep -q Traceback <<<"$out" || ! grep -q unreadable <<<"$out"; then
  echo "FAIL shared check reports a corrupt .docx as unreadable without a traceback"; failures=$((failures + 1))
else echo "ok   shared check reports a corrupt .docx as unreadable without a traceback"; fi
printf 'Exif claude' > "$work/out/photo.tiff"
out="$(cd "$work/out" && python3 "$CHECK" binaries photo.tiff 2>&1)"; rc=$?
check "shared check refuses a type it can't read" 1
cp -- "$work/fx/bad-text.png" "$work/out/--dash.png"
out="$(cd "$work/out" && python3 "$CHECK" binaries --dash.png 2>&1)"; rc=$?
check "shared check refuses an option-looking name without --" 2
out="$(cd "$work/out" && python3 "$CHECK" binaries -- --dash.png 2>&1)"; rc=$?
check "shared check reads a --name after --" 1

# Tracked files in a repo (validate.sh and the ship)
for f in "$work"/fx/bad-*; do
  name="${f##*/}"
  d="$work/repo-$name"
  mkdir -p "$d/assets"
  g "$d" init -q
  cp -- "$work"/fx/clean.* "$d/assets/"
  cp -- "$f" "$d/assets/$name"
  g "$d" add -A; g "$d" commit -q -m fixtures
  out="$(cd "$d" && python3 "$CHECK" binaries 2>&1)"; rc=$?
  check "tracked check refuses $name" 1
done
d="$work/repo-clean"
mkdir -p "$d/assets"; g "$d" init -q
cp -- "$work"/fx/clean.* "$d/assets/"; g "$d" add -A; g "$d" commit -q -m fixtures
out="$(cd "$d" && python3 "$CHECK" binaries 2>&1)"; rc=$?
check "tracked check passes clean files" 0

# Staged: the index is checked, not the working tree
d="$work/repo-staged"
mkdir -p "$d"; g "$d" init -q
cp -- "$work/fx/bad-text.png" "$d/logo.png"; g "$d" add logo.png
cp -- "$work/fx/clean.png" "$d/logo.png"
out="$(cd "$d" && python3 "$CHECK" staged 2>&1)"; rc=$?
check "staged check reads the index, not the clean working file" 1
g "$d" add logo.png
out="$(cd "$d" && python3 "$CHECK" staged 2>&1)"; rc=$?
check "staged check passes a clean staged file" 0
set -e

echo
if [ "$failures" -eq 0 ]; then echo "test-attribution-images: $cases cases passed"; else echo "test-attribution-images: $failures of $cases cases failed"; exit 1; fi
