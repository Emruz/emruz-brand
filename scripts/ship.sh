#!/usr/bin/env bash
# Test, review-gate, PR, merge, tag and release emruz-brand in one go.
#
#   scripts/ship.sh v26.12.7              one issue
#   scripts/ship.sh v26.12.7 v26.12.8     a stack: every version in this ship
#
# Run on the last branch of the ship, with its work committed, a "## vYY.MM.N"
# section in CHANGELOG.md for each version (written by hand, newest first), and
# the review record (LAUNCH/reviews/<branch>.md) committed alone as the last
# commit (repo-pr-review).
#
# Steps:
#   1. Checks before anything leaves the Mac: the versions are the newest
#      CHANGELOG sections, numbered in order with no gaps, in this month, and
#      built on a release that is tagged on origin; no tag exists yet; the git
#      hooks are on; the working tree is clean.
#   2. Review gate (scripts/ship-gate.sh push), local tests (scripts/test.sh) and
#      the attribution check (scripts/attribution_check.py) on the branch's
#      commits, tracked files, images, release notes and PR body.
#   3. Push, the gate again (ship-gate.sh pr), open or update the PR to main with
#      the CHANGELOG sections, "Closes #N" for each issue in them, and the review
#      note. ship-gate.sh merge waits for the checks and refuses on any failure.
#   4. Merge the PR (merge commit, branch deleted) only if its head is still the
#      commit the gate passed, then update local main.
#   5. Tag the PR's merge commit with each version and create a GitHub Release
#      per version with its CHANGELOG section as notes; the newest is latest.
# Stops at the first failure; rerun the same command after fixing it. After the
# merge, a failure prints the commands to finish by hand.
# Rollback: consumers stay on their pinned tag; fix forward with a new release.
#
# Needs the GitHub CLI signed in (brew install gh && gh auth login) and gitleaks
# for the pre-commit hook (brew install gitleaks).
set -euo pipefail
cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
. scripts/lib.sh

USAGE="usage: scripts/ship.sh vYY.MM.N [vYY.MM.N]..."
[ $# -gt 0 ] || die "$USAGE"
for v in "$@"; do case "$v" in -*) die "$USAGE" ;; esac; done

step "1/5 Checks"
command -v gh >/dev/null 2>&1 || die "gh isn't installed: brew install gh && gh auth login"
gh auth status >/dev/null 2>&1 || die "gh isn't signed in: gh auth login"
BRANCH="$(git symbolic-ref --quiet --short HEAD)" || die "detached HEAD; check out the feature branch"
case "$BRANCH" in main|master) die "on $BRANCH; ship from the feature branch" ;; esac
[ -z "$(git status --porcelain)" ] || die "uncommitted or untracked files; commit, stash or remove them first"
[ "$(git config --local --get core.hooksPath || true)" = ".githooks" ] || die "git hooks are off; run scripts/install-hooks.sh"
REPO="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
git fetch -q --tags origin main
BASE="$(check_versions CHANGELOG.md "$(date +%y.%m)" "$@")" || die "fix CHANGELOG.md, then rerun"
git ls-remote --exit-code --tags origin "refs/tags/$BASE" >/dev/null 2>&1 ||
  die "$BASE, the release this ship builds on, isn't tagged on origin. Ship it first."
VERSIONS=()
while IFS= read -r v; do VERSIONS+=("$v"); done < <(printf '%s\n' "$@" | sort -t. -k1,1 -k2,2n -k3,3n)
NEWEST="${VERSIONS[${#VERSIONS[@]} - 1]}"
for v in "${VERSIONS[@]}"; do
  git rev-parse -q --verify "refs/tags/$v" >/dev/null && die "tag $v already exists locally"
  git ls-remote --exit-code --tags origin "refs/tags/$v" >/dev/null 2>&1 && die "tag $v already exists on origin"
done
ISSUES=()
while IFS= read -r n; do ISSUES+=("$n"); done < <(changelog_issues CHANGELOG.md "${VERSIONS[@]}")
STRAY="$(stray_closing CHANGELOG.md "${VERSIONS[@]}")"
[ -z "$STRAY" ] || die "the CHANGELOG sections use a closing keyword GitHub would act on: $(printf '%s' "$STRAY" | paste -sd, -). Reword it (\"see #N\")"
[ "${#ISSUES[@]}" -gt 0 ] || die "no (#N) issue in the CHANGELOG entries for ${VERSIONS[*]}"
echo "Shipping ${VERSIONS[*]} from $BRANCH on $BASE; closes $(printf '#%s ' "${ISSUES[@]}")"

step "2/5 Review gate, tests and attribution"
scripts/ship-gate.sh push || exit 1
scripts/test.sh
python3 scripts/attribution_check.py all --base origin/main || die "attribution check failed (above); nothing was pushed"
NOTES=""
for ((i = ${#VERSIONS[@]} - 1; i >= 0; i--)); do
  v="${VERSIONS[i]}"
  SECTION="$(changelog_section CHANGELOG.md "$v")"
  printf '%s\n' "$SECTION" | python3 scripts/attribution_check.py text - ||
    die "the release notes for $v carry attribution (above); nothing was pushed"
  NOTES="$NOTES## $v"$'\n'"$SECTION"$'\n\n'
done
NOTES="$NOTES$(printf 'Closes #%s\n' "${ISSUES[@]}")"
REVIEW_NOTE="$(scripts/ship-gate.sh pr-body)" || die "no review record for HEAD"
NOTES="$NOTES"$'\n\n'"$REVIEW_NOTE"
printf '%s\n' "$NOTES" | python3 scripts/attribution_check.py text - ||
  die "the PR body carries attribution (above); nothing was pushed"

step "3/5 PR from $BRANCH, waiting for checks"
git push -q -u origin "$BRANCH:$BRANCH"
scripts/ship-gate.sh pr || exit 1
TITLE="emruz-brand ${VERSIONS[*]}"
PR="$(gh pr list --repo "$REPO" --head "$BRANCH" --base main --state open --json number --jq '.[0].number // ""')"
if [ -n "$PR" ]; then
  gh pr edit "$PR" --repo "$REPO" --title "$TITLE" --body "$NOTES" >/dev/null
  echo "Updated PR #$PR"
else
  gh pr create --repo "$REPO" --base main --head "$BRANCH" --title "$TITLE" --body "$NOTES" >/dev/null
  PR="$(gh pr list --repo "$REPO" --head "$BRANCH" --base main --state open --json number --jq '.[0].number // ""')"
  [ -n "$PR" ] || die "PR created but its number can't be read; check GitHub, then rerun"
  echo "Opened PR #$PR"
fi
HEAD_SHA="$(git rev-parse HEAD)"
scripts/ship-gate.sh merge "$PR" || exit 1

step "4/5 Merging PR #$PR"
gh pr merge "$PR" --repo "$REPO" --merge --delete-branch --match-head-commit "$HEAD_SHA"
MERGE_SHA="$(gh pr view "$PR" --repo "$REPO" --json mergeCommit --jq '.mergeCommit.oid // ""')"
release_cmd() { # version, latest: a paste-ready Release command
  printf "bash -c '. scripts/lib.sh && changelog_section CHANGELOG.md %s' | gh release create %s --repo %s --verify-tag --title %s --notes-file - --latest=%s" "$1" "$1" "$REPO" "$1" "$2"
}
finish_by_hand() {
  local v sha latest
  sha="${MERGE_SHA:-\"\$(gh pr view $PR --repo $REPO --json mergeCommit --jq .mergeCommit.oid)\"}"
  echo "ship: PR #$PR is merged. Check its merge commit on GitHub, then from main finish by hand (skip any tag or Release that already exists):" >&2
  for v in "${VERSIONS[@]}"; do
    latest=false
    [ "$v" = "$NEWEST" ] && latest=true
    echo "  git tag -a $v -m \"emruz-brand $v\" $sha && git push origin refs/tags/$v" >&2
    echo "  $(release_cmd "$v" "$latest")" >&2
  done
  exit 1
}
[[ $MERGE_SHA =~ ^[0123456789abcdef]{40}$ ]] || { MERGE_SHA=""; finish_by_hand; }
git checkout -q main || finish_by_hand
git pull -q --ff-only origin main || finish_by_hand
git branch -D "$BRANCH" >/dev/null 2>&1 || true
[ "$(git rev-parse -q --verify "$MERGE_SHA^2" 2>/dev/null || true)" = "$HEAD_SHA" ] || {
  echo "ship: ${MERGE_SHA:0:12} isn't the merge of ${HEAD_SHA:0:12}" >&2; finish_by_hand; }

step "5/5 Tags and Releases"
for v in "${VERSIONS[@]}"; do
  git tag -a "$v" -m "emruz-brand $v" "$MERGE_SHA" || finish_by_hand
  git push -q origin "refs/tags/$v" || finish_by_hand
  latest=false
  [ "$v" = "$NEWEST" ] && latest=true
  changelog_section CHANGELOG.md "$v" |
    gh release create "$v" --repo "$REPO" --verify-tag --title "$v" --notes-file - --latest="$latest" >/dev/null ||
    die "tag $v is pushed but its Release failed. From main: $(release_cmd "$v" "$latest")"
  echo "Released $v"
done
echo
echo "emruz-brand ${VERSIONS[*]} shipped: PR #$PR merged, tagged on ${MERGE_SHA:0:7}. Newest: $NEWEST."
