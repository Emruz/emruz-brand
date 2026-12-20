#!/usr/bin/env bash
# Shared functions for scripts/ship.sh. Sourced, not run. Bash 3.2 safe (macOS).
# CHANGELOG.md sections are "## vYY.MM.N", newest first; N starts at 1 each month.

die() { echo "ship: $*" >&2; exit 1; }
step() { printf '\n== %s\n' "$*"; }

RE_VERSION='^v[0123456789]{2}\.[0123456789]{2}\.[0123456789]{1,3}$'

# changelog_versions FILE: every "## vYY.MM.N" heading, in file order
changelog_versions() {
  LC_ALL=C sed -n 's/^## \(v[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)[[:space:]]*$/\1/p' "$1"
}

# changelog_section FILE VERSION: the section body, without its heading
changelog_section() {
  awk -v h="## $2" '
    $0 == h {on=1; next}
    on && /^## / {exit}
    on { line[++n] = $0; if ($0 != "") last = n }
    END { for (i = 1; i <= last; i++) print line[i] }' "$1"
}

# changelog_issues FILE VERSION...: issue numbers from "(#N," or "(#N)" in each
# section's entry lines, so a hex color such as "(#155DFC" is not read as an
# issue; "- Consumers" lines name other repos' issues and are skipped
changelog_issues() {
  local file="$1" v
  shift
  for v in "$@"; do changelog_section "$file" "$v"; done |
    grep -E '^- ' | grep -vE '^- Consumers' |
    grep -oE '\(#[0123456789]+[,)]' | tr -d '(#,)' | sort -n -u
}

# next_after OLDER: true when NEWER follows OLDER with no gap
next_after() { # newer older
  local ny nm nn oy om on
  IFS=. read -r ny nm nn <<<"${1#v}"
  IFS=. read -r oy om on <<<"${2#v}"
  if [ "$ny.$nm" = "$oy.$om" ]; then
    [ "$((10#$nn))" -eq "$((10#$on + 1))" ]
  else
    [ "$((10#$nn))" -eq 1 ] && [ "$((10#$ny * 100 + 10#$nm))" -gt "$((10#$oy * 100 + 10#$om))" ]
  fi
}

# check_versions FILE MONTH VERSION...: the versions are the newest sections of
# FILE, numbered in order with no gaps, and the newest is in MONTH (YY.MM).
# Prints the release they build on (the next older section). Fails with a reason.
check_versions() {
  local file="$1" month="$2" v i n all want base
  shift 2
  [ $# -gt 0 ] || { echo "no versions given" >&2; return 1; }
  for v in "$@"; do
    [[ $v =~ $RE_VERSION ]] || { echo "$v is not a vYY.MM.N version" >&2; return 1; }
  done
  all=()
  while IFS= read -r v; do all+=("$v"); done < <(changelog_versions "$file")
  n=$#
  [ "${#all[@]}" -gt "$n" ] || { echo "CHANGELOG.md has no release older than the ones being shipped" >&2; return 1; }
  [ "$(printf '%s\n' "$@" | sort -u | wc -l | tr -d ' ')" -eq "$n" ] || { echo "a version is listed twice" >&2; return 1; }
  want="$(printf '%s\n' "$@" | sort -t. -k1,1r -k2,2nr -k3,3nr)"
  [ "$(printf '%s\n' "${all[@]:0:n}")" = "$want" ] ||
    { echo "the versions shipped must be the newest $n CHANGELOG section(s): $(printf '%s ' "${all[@]:0:n}")" >&2; return 1; }
  for ((i = 0; i < n; i++)); do
    next_after "${all[i]}" "${all[i + 1]}" ||
      { echo "${all[i]} doesn't follow ${all[i + 1]} (numbers go up by one; N starts at 1 in a new month)" >&2; return 1; }
  done
  [ "${all[0]:1:5}" = "$month" ] ||
    { echo "${all[0]} is not in the current month ($month); renumber it as the next version for $month" >&2; return 1; }
  base="${all[n]}"
  printf '%s\n' "$base"
}

# stray_closing FILE VERSION...: closing keywords (closes, fixes, resolves...)
# with "#N" in the sections; GitHub would close those issues from the PR body
stray_closing() {
  local file="$1" v
  shift
  for v in "$@"; do changelog_section "$file" "$v"; done |
    grep -oiE '(^|[^A-Za-z])(close[sd]?|fix(e[sd])?|resolve[sd]?):?[[:space:]]+[A-Za-z0-9_./-]*#[0123456789]+' |
    sed 's/^[^A-Za-z]//' || true
}
