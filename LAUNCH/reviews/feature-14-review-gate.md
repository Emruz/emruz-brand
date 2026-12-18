# PR review: feature/14-review-gate

Commit: aa6087885ba83e78b6d2ad5aa565010b92ea705b
Base: 561250a5f7dbcfac44b93db54def0e2082e21195
Date: 2026-12-17
Critical: 0
High: 0
Medium: 0
Low: 2

<!-- The lines above are parsed by scripts/ship-gate.sh and the pr-review-record Action. Keep them exact. -->

## Scope
- Files reviewed: 12, lines changed: +1001/-0 across 16 files
- Skipped: LAUNCH/ (repo-rules.md, ruleset-main.json, license-checklist.md)
- Lanes: logic, injection and data access, edge cases and performance, sensitive paths. Isolated: no (lanes run in turn in one session, then a separate verification pass re-reading each cited line)
- Sensitive paths touched: none (no auth, payments or data deletion; scripts/ship.sh merges, tags and publishes Releases and was read in full)
- Attribution: clean (attribution_check.py all --base 561250a: 0 findings in commits, tracked text files and images)
- Kit copies: scripts/ship-gate.sh, scripts/install-hooks.sh, .githooks/pre-commit, .githooks/pre-push and .github/workflows/pr-review-record.yml are byte-identical to emruz-kits repo-pr-review at c2c5995; reviewed for how this repo calls them, not re-reviewed line by line

## Findings
| ID | Sev | Title | Location | Fix |
|---|---|---|---|---|
| L-1 | Low | JPEG metadata scan stops at fill bytes | scripts/check.py:60 | Skip runs of 0xFF before a marker |
| L-2 | Low | Asset paths checked only in products/ | scripts/check.py:118 | Extend the scan to README.md and shared.json if they ever name assets |

### L-1 JPEG metadata scan stops at fill bytes
- Problem: a JPEG with 0xFF fill bytes between segments is read as marker 0xFF with a wrong length, so a later APP1 (EXIF) segment can be skipped and the file passes.
- Evidence: `while i + 4 <= len(data) and data[i] == 0xFF: marker = data[i + 1]` with no handling of repeated 0xFF.
- Fix: advance past consecutive 0xFF bytes before reading the marker.
- Verifier: confirmed in code; no JPEG in the repo today, so not reachable on current files.

### L-2 Asset paths checked only in products/
- Problem: asset references in the root README.md or shared.json are not checked.
- Evidence: the scan loops over products/<p>/brand.json and products/<p>/**/*.md only.
- Fix: add those files to the scan when they reference assets.
- Verifier: confirmed; neither file references an asset today.

## Checked, no finding
- scripts/ship.sh:36-63: refuses options, detached HEAD, main, dirty or untracked tree, hooks off, versions out of order, gaps or month, base not tagged on origin (v26.12.6 is tagged), existing tags, stray closing keywords, no issue numbers.
- scripts/ship.sh:65-92: gate before push and after; PR body is data passed to gh (no shell interpolation of CHANGELOG text); merge gate waits for checks.
- scripts/ship.sh:95-110: merge pinned with --match-head-commit; merge commit checked as the merge of HEAD before tagging; failures after merge print paste-ready commands.
- scripts/ship.sh:113-125: tags are annotated on the merge commit; one Release per version; only the newest is latest; set -e with && inside loops checked to continue (bash 5 and the owner's bash 3.2 run of scripts/test.sh).
- scripts/lib.sh: version parsing uses fixed character classes; 10# arithmetic avoids octal on 08 and 09; awk gets the heading through -v, not program text.
- scripts/check.py: git called with core.fsmonitor disabled; JSON and SVG parsed from repo files only; asset paths normalised and refused when they leave the product folder.
- .github/workflows/pr-review-record.yml: contents read only, checkout pinned to a SHA with persist-credentials false, head_ref passed through env.
- Tests: scripts/test.sh passes (repo checks 0 problems, check.py 16/16, ship rules 16/16) here and on the owner's Mac (bash 3.2.57). Gate and hook proofs on a throwaway clone with a local bare remote: missing record, stale record, Critical record, gate on main, push to main, force push and commit without gitleaks refused; gitleaks refused a planted fake AWS key (owner's Mac). shellcheck on the owner's Mac: the notes found were fixed in d37cafb.

## Dropped
- none

## Not reviewed
- scripts/ship.sh end to end against GitHub (PR, merge, tag, Release): runs on the first ship.
- ship-gate.sh merge with a failing check: needs a PR.
- shellcheck after d37cafb and aa60878: to rerun on the owner's Mac.
- GitHub settings: in LAUNCH/repo-rules.md, applied by the owner.
