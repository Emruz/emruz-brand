#!/usr/bin/env bash
# Self-test for the CHANGELOG rules scripts/ship.sh applies (scripts/lib.sh):
# good stacks pass, and gaps, wrong order, wrong month, unknown or duplicate
# versions, older-than-newest versions and stray closing keywords are refused,
# and hex colors such as (#155DFC are not read as issue numbers.
#   scripts/test-ship.sh
set -euo pipefail
cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
. scripts/lib.sh
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT INT TERM
pass=0
fail=0
ok() { pass=$((pass + 1)); echo "ok   $1"; }
bad() { fail=$((fail + 1)); echo "FAIL $1"; }

log() { # file, headings newest first
  local f="$1" v
  shift
  printf '# Changelog\n\nIntro.\n\n' >"$f"
  for v in "$@"; do printf '## %s\n- Entry for %s (#%s, branch b, 2026-12-17): text.\n- Consumers: none (see Emruz/other#99).\n\n' "$v" "$v" "${v##*.}" >>"$f"; done
}

accept() { # name, want-base, file, month, versions...
  local name="$1" want="$2" file="$3" month="$4" got
  shift 4
  if got="$(check_versions "$file" "$month" "$@" 2>"$TMP/err")" && [ "$got" = "$want" ]; then ok "$name"
  else bad "$name (got '${got:-}': $(cat "$TMP/err"))"; fi
}
refuse() { # name, file, month, versions...
  local name="$1" file="$2" month="$3"
  shift 3
  if check_versions "$file" "$month" "$@" >/dev/null 2>&1; then bad "$name (accepted)"; else ok "$name"; fi
}

F="$TMP/c.md"
log "$F" v26.12.7 v26.12.6 v26.12.5
accept "one version on its base" v26.12.6 "$F" 26.12 v26.12.7
log "$F" v26.12.8 v26.12.7 v26.12.6
accept "stack of two, any order" v26.12.6 "$F" 26.12 v26.12.7 v26.12.8
log "$F" v27.01.1 v26.12.7 v26.12.6
accept "new month starts at 1" v26.12.7 "$F" 27.01 v27.01.1
log "$F" v26.12.9 v26.12.7 v26.12.6
refuse "gap in numbers" "$F" 26.12 v26.12.9
log "$F" v27.01.2 v26.12.7
refuse "new month not starting at 1" "$F" 27.01 v27.01.2
log "$F" v26.12.7 v26.12.6
refuse "version from another month" "$F" 27.01 v26.12.7
log "$F" v26.12.8 v26.12.7 v26.12.6
refuse "not the newest section" "$F" 26.12 v26.12.7
refuse "version not in CHANGELOG" "$F" 26.12 v26.12.9
refuse "version listed twice" "$F" 26.12 v26.12.8 v26.12.8
refuse "malformed version" "$F" 26.12 26.12.8
refuse "no release to build on" "$F" 26.12 v26.12.8 v26.12.7 v26.12.6
log "$F" v26.12.7 v26.12.8 v26.12.6
refuse "sections out of order" "$F" 26.12 v26.12.7 v26.12.8

log "$F" v26.12.8 v26.12.7 v26.12.6
if [ "$(changelog_issues "$F" v26.12.7 v26.12.8 | paste -sd' ' -)" = "7 8" ]; then ok "issues from entries, Consumers lines skipped"; else bad "issues: $(changelog_issues "$F" v26.12.7 v26.12.8 | paste -sd' ' -)"; fi
if [ "$(changelog_section "$F" v26.12.7 | head -n 1)" = "- Entry for v26.12.7 (#7, branch b, 2026-12-17): text." ]; then ok "section body read"; else bad "section body"; fi
if [ -z "$(stray_closing "$F" v26.12.8)" ]; then ok "no stray closing keyword"; else bad "false stray closing keyword"; fi
printf '## v26.12.9\n- Thing (#9): fixes #3 and Closes Emruz/other#4.\n\n' | cat - "$F" >"$TMP/s.md"
if [ "$(stray_closing "$TMP/s.md" v26.12.9 | wc -l | tr -d ' ')" = 2 ]; then ok "stray closing keywords found"; else bad "stray: $(stray_closing "$TMP/s.md" v26.12.9)"; fi

printf '## v26.12.9\n- Tile (#155DFC to #0F172B) and smile (#1E3A8A), fix (#9, branch b): text.\n- Icon (#12): text.\n\n' | cat - "$F" >"$TMP/h.md"
if [ "$(changelog_issues "$TMP/h.md" v26.12.9 | paste -sd' ' -)" = "9 12" ]; then ok "hex colors in parentheses are not issues"; else bad "hex issues: $(changelog_issues "$TMP/h.md" v26.12.9 | paste -sd' ' -)"; fi
printf '## v26.12.9\n- Tile (#155DFC to #0F172B), smile (#123456 navy): text.\n\n' | cat - "$F" >"$TMP/h.md"
if [ -z "$(changelog_issues "$TMP/h.md" v26.12.9)" ]; then ok "hex-only section yields no issue"; else bad "hex-only issues: $(changelog_issues "$TMP/h.md" v26.12.9 | paste -sd' ' -)"; fi

echo "ship rules self-test: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
