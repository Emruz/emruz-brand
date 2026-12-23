#!/usr/bin/env sh
# Turn on the repo's git hooks (from repo-pr-review). Run once per clone:
#   scripts/install-hooks.sh
# Points git at .githooks/, which is versioned, so hook updates arrive with a pull.
#   pre-commit  gitleaks on staged changes, no metadata in staged images
#   pre-push    no pushes to main, no force pushes
set -eu
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "run inside a git repo" >&2; exit 1; }
cd "$ROOT"
[ -d .githooks ] || { echo "no .githooks/ folder in $ROOT" >&2; exit 1; }

current="$(git config --local --get core.hooksPath || true)"
if [ -n "$current" ] && [ "$current" != ".githooks" ]; then
  echo "core.hooksPath is already $current (another hook manager)." >&2
  echo "Add .githooks/pre-commit and .githooks/pre-push to that manager instead, then re-run." >&2
  exit 1
fi

hooks_dir="$(git rev-parse --git-path hooks)"
old=""
for h in "$hooks_dir"/*; do
  [ -e "$h" ] || [ -L "$h" ] || continue
  case "$h" in *.sample) continue ;; esac
  old="${old:+$old
}${h##*/}"
done
[ -z "$old" ] || echo "note: git will stop running these hooks in $hooks_dir: $old" >&2

chmod +x .githooks/*
git config --local core.hooksPath .githooks
on=""
for h in .githooks/*; do
  [ -e "$h" ] || [ -L "$h" ] || continue
  on="$on${h##*/} "
done
echo "hooks on: $on"

command -v gitleaks >/dev/null 2>&1 ||
  echo "warning: gitleaks isn't installed; every commit will stop until it is (brew install gitleaks)" >&2
exit 0
