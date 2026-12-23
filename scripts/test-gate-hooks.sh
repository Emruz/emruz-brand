#!/usr/bin/env bash
# Proves ship-gate.sh and the hooks deny, not just pass. Each case builds a
# throwaway git repo holding copies of them, runs one step and checks the exit
# code and the message.
#   scripts/test-gate-hooks.sh
# Needs git and python3, and attribution-check's attribution_check.py and
# make_fixtures.py (beside this script in a repo, in skills/ip/attribution-check/
# in emruz-kits). Run by validate.sh in emruz-kits; repos run it from the ship
# script and CI after repo-pr-review's Install mode copies it to scripts/.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$HERE/ship-gate.sh" ] && [ -d "$HERE/hooks" ]; then
  GATE="$HERE/ship-gate.sh"; HOOKS="$HERE/hooks"; ATTR="$HERE/../../ip/attribution-check"
else
  # Installed layout: scripts/ship-gate.sh and .githooks/ at the repo root
  GATE="$HERE/ship-gate.sh"; HOOKS="$HERE/../.githooks"; ATTR="$HERE"
fi
[ -f "$GATE" ] || { echo "ship-gate.sh not found next to $0"; exit 1; }
[ -f "$HOOKS/pre-push" ] || { echo "pre-push hook not found in $HOOKS"; exit 1; }
[ -f "$HOOKS/pre-commit" ] || { echo "pre-commit hook not found in $HOOKS"; exit 1; }
[ -f "$ATTR/attribution_check.py" ] && [ -f "$ATTR/make_fixtures.py" ] ||
  { echo "attribution_check.py and make_fixtures.py not found in $ATTR (attribution-check Install mode)"; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "python3 isn't installed"; exit 1; }

work="$(mktemp -d)" || { echo "could not make a temp folder"; exit 1; }
trap 'rm -rf -- "$work"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

failures=0
cases=0
ZERO=0000000000000000000000000000000000000000

# g NAME ARGS...: git in repo NAME with no hooks or fsmonitor from global config
g() {
  local d="$work/$1"; shift
  git -C "$d" -c core.hooksPath=/dev/null -c core.fsmonitor= -c user.name=t -c user.email=t@example.invalid "$@"
}

# repo NAME: a git repo on branch feature/t with the gate committed.
repo() {
  mkdir -p -- "$work/$1/scripts"
  cp -- "$GATE" "$work/$1/scripts/ship-gate.sh"
  g "$1" init -q
  g "$1" checkout -q -b feature/t
  g "$1" add scripts/ship-gate.sh
  g "$1" commit -q -m gate
}

commit() { # NAME MESSAGE: commits what is staged in repo NAME
  g "$1" commit -q -m "$2"
}

# check LABEL WANT_EXIT WANT_TEXT OUT RC
check() {
  cases=$((cases + 1))
  if [ "$5" != "$2" ]; then
    echo "FAIL $1: exit $5, wanted $2"; printf '%s\n' "$4" | sed 's/^/    /'; failures=$((failures + 1))
  elif ! printf '%s\n' "$4" | grep -F -- "$3" >/dev/null; then
    echo "FAIL $1: output lacks \"$3\""; printf '%s\n' "$4" | sed 's/^/    /'; failures=$((failures + 1))
  else
    echo "ok   $1"
  fi
}

# gate NAME [ENV=VALUE]... -- ARGS...: runs the gate inside repo NAME
gate() {
  local d="$work/$1"; shift
  local envs=()
  while [ "$1" != "--" ]; do envs+=("$1"); shift; done
  shift
  (cd "$d" && env ${envs[@]+"${envs[@]}"} bash scripts/ship-gate.sh "$@" 2>&1)
}

# prepush NAME LINE [ENV=VALUE]: runs the pre-push hook with one ref line on stdin
prepush() {
  local d="$work/$1" line="$2"; shift 2
  (cd "$d" && printf '%s\n' "$line" | env "$@" sh "$HOOKS/pre-push" 2>&1)
}

# --- pre-push: main and master stay protected whatever PROTECTED_BRANCHES says
repo hook
sha="$(g hook rev-parse HEAD)"
set +e
out="$(prepush hook "refs/heads/feature/t $sha refs/heads/main $ZERO" PROTECTED_BRANCHES=release)"; rc=$?
check "pre-push refuses main with PROTECTED_BRANCHES set" 1 "refusing to push to main" "$out" "$rc"
out="$(prepush hook "refs/heads/feature/t $sha refs/heads/master $ZERO" PROTECTED_BRANCHES=release)"; rc=$?
check "pre-push refuses master with PROTECTED_BRANCHES set" 1 "refusing to push to master" "$out" "$rc"
out="$(prepush hook "refs/heads/feature/t $sha refs/heads/release $ZERO" PROTECTED_BRANCHES=release)"; rc=$?
check "pre-push refuses a branch PROTECTED_BRANCHES adds" 1 "refusing to push to release" "$out" "$rc"
out="$(prepush hook "refs/heads/feature/t $sha refs/heads/main $ZERO" PROTECTED_BRANCHES=)"; rc=$?
check "pre-push refuses main with PROTECTED_BRANCHES empty" 1 "refusing to push to main" "$out" "$rc"
out="$(prepush hook "refs/heads/feature/t $sha refs/heads/feature/t $ZERO" PROTECTED_BRANCHES=release)"; rc=$?
check "pre-push allows a new feature branch" 0 "" "$out" "$rc"
set -e

# --- ship-gate.sh: bad settings refuse before any step, even with other problems present
repo bad
printf 'x\n' > "$work/bad/stray.txt"
set +e
out="$(gate bad SHIP_CHECK_TIMEOUT=abc -- push)"; rc=$?
check "gate refuses a non-numeric timeout before any step" 1 "SHIP_CHECK_TIMEOUT must be a number" "$out" "$rc"
out="$(gate bad SHIP_CHECK_INTERVAL=4 -- push)"; rc=$?
check "gate refuses an interval under 5 before any step" 1 "at least 5 seconds" "$out" "$rc"
out="$(gate bad SHIP_CHECK_INTERVAL=1x -- record "$ZERO" feature/t)"; rc=$?
check "gate refuses a non-numeric interval on record" 1 "SHIP_CHECK_INTERVAL must be a number" "$out" "$rc"
out="$(gate bad -- push)"; rc=$?
check "gate refuses untracked files" 1 "untracked files" "$out" "$rc"
set -e

# --- ship-gate.sh: a missing record refuses, a record committed alone passes
repo rec
printf 'code\n' > "$work/rec/a.txt"; g rec add a.txt; commit rec code
set +e
out="$(gate rec -- push)"; rc=$?
check "gate refuses without a review record" 1 "no review record" "$out" "$rc"
set -e
parent="$(g rec rev-parse HEAD)"
mkdir -p "$work/rec/LAUNCH/reviews"
printf 'Commit: %s\nCritical: 0\nHigh: 0\nMedium: 0\nLow: 0\n' "$parent" > "$work/rec/LAUNCH/reviews/feature-t.md"
g rec add LAUNCH/reviews/feature-t.md; commit rec record
set +e
out="$(gate rec -- push)"; rc=$?
check "gate passes a record committed alone" 0 "review record OK" "$out" "$rc"
set -e

# --- pre-commit: staged images with metadata stop the commit (stub gitleaks passes)
mkdir -p "$work/bin"
printf '#!/bin/sh\nexit 0\n' > "$work/bin/gitleaks"; chmod +x "$work/bin/gitleaks"
python3 "$ATTR/make_fixtures.py" "$work/fx"

# precommit NAME: commits what is staged in repo NAME with the real pre-commit hook
precommit() {
  (cd "$work/$1" && PATH="$work/bin:$PATH" git -c core.hooksPath=.githooks -c core.fsmonitor= \
    -c user.name=t -c user.email=t@example.invalid commit -q -m test 2>&1)
}
hookrepo() { # NAME: repo with the hook and the checker installed
  repo "$1"
  mkdir -p "$work/$1/.githooks"
  cp -- "$HOOKS/pre-commit" "$work/$1/.githooks/pre-commit"
  cp -- "$ATTR/attribution_check.py" "$work/$1/scripts/attribution_check.py"
  g "$1" add -A; commit "$1" hooks
}
set +e
for f in "$work"/fx/bad-*; do
  name="${f##*/}"
  hookrepo "pc-$name"
  cp -- "$f" "$work/pc-$name/$name"; g "pc-$name" add -- "$name"
  out="$(precommit "pc-$name")"; rc=$?
  check "pre-commit refuses staged $name" 1 "carry metadata" "$out" "$rc"
done
hookrepo pc-clean
cp -- "$work"/fx/clean.* "$work/pc-clean/"; g pc-clean add -A
out="$(precommit pc-clean)"; rc=$?
check "pre-commit passes clean staged images" 0 "" "$out" "$rc"
hookrepo pc-index
cp -- "$work/fx/bad-c2pa.png" "$work/pc-index/logo.png"; g pc-index add logo.png
cp -- "$work/fx/clean.png" "$work/pc-index/logo.png"
out="$(precommit pc-index)"; rc=$?
check "pre-commit checks the staged copy, not the working file" 1 "carry metadata" "$out" "$rc"
hookrepo pc-nochecker
g pc-nochecker rm -q scripts/attribution_check.py; commit pc-nochecker drop
cp -- "$work/fx/clean.png" "$work/pc-nochecker/logo.png"; g pc-nochecker add logo.png
out="$(precommit pc-nochecker)"; rc=$?
check "pre-commit refuses a staged image when the checker is missing" 1 "attribution_check.py is missing" "$out" "$rc"
g pc-nochecker reset -q
printf 'text\n' > "$work/pc-nochecker/notes.txt"; g pc-nochecker add notes.txt
out="$(precommit pc-nochecker)"; rc=$?
check "pre-commit passes text without the checker" 0 "" "$out" "$rc"
set -e

echo
if [ "$failures" -eq 0 ]; then echo "test-gate-hooks: $cases cases passed"; else echo "test-gate-hooks: $failures of $cases cases failed"; exit 1; fi
