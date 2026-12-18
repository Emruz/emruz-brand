# Licence checklist: Emruz/emruz-brand

oss-license-audit for #14, 2026-12-17. Not legal advice.

How it ships: a public git repo of brand JSON, docs and assets, pinned by consumers as a submodule. No runtime dependencies, nothing compiled, no package manifests. Asset licences are recorded in a `SOURCE.md` beside copied files.

New tools in #14 (development and CI only; neither ships to consumers):

| Component | Use | Version | Licence | Source |
|---|---|---|---|---|
| gitleaks | pre-commit hook, run on the owner's Mac (brew install gitleaks) | 8.19 or later | MIT | github.com/gitleaks/gitleaks LICENSE, read 2026-12-17 |
| actions/checkout | pr-review-record workflow | 3d3c42e5aac5ba805825da76410c181273ba90b1 (v7.0.1) | MIT | LICENSE at that commit, read 2026-12-17 |

The scripts in `scripts/` and `.githooks/` are Emruz's own (from emruz-kits repo-pr-review, plus check.py, lib.sh, ship.sh and tests written for this repo). Python and git are used from the system; no packages are installed.

| # | Check | Result |
|---|---|---|
| 1 | No AGPL or SSPL in hosted services | Pass: none |
| 2 | No GPL in distributed binaries | N/A: no binaries |
| 3 | LGPL linking | N/A |
| 4 | No non-commercial or source-available licences | Pass |
| 5 | Unknown licences resolved | Pass |
| 6 | Apache-2.0 NOTICE files kept | N/A: none |
| 7 | Fonts, images, icons and media licensed, with proof | Not re-audited in #14 (no asset changes); see each `SOURCE.md` |
| 8 | Project licence file present | Owner to decide: the repo has no LICENSE file |

No notices file: nothing third-party is redistributed.
