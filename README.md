# emruz-brand

Shared brand config for Emruz products. This repo is the source of truth: consumers read it, they never copy or hard-code its values.

## Layout

| Path | What it is |
|---|---|
| `shared.json` | Values shared by every product. Read it for anything not specific to one product. |
| `products/emruz/` | The Emruz brand on emruz.com and its social profiles, with the wordmark and mark files (from v26.12.18). |
| `products/motiv/` | Motiv and Motiv Brain. |
| `products/motiv-maestro/` | Motiv Maestro. Same colors, fonts and web values as Motiv; its own name, identity, voice, logo and app icon (from v26.12.11). |
| `CHANGELOG.md` | Releases, newest first. |
| `CLAUDE.md` | Claude Code instructions. It imports the Emruz rules from the private emruz-hub repo, read from a checkout next to this one (`../emruz-hub`). |
| `LAUNCH/` | Review records (see below). |
| `.emruz/project.toml` | Tenant and slug of this repo's vault folder, where working notes, audits and research are kept, and `[attribution]`: the only author allowed on commits and the files the attribution check skips. |
| `scripts/` | Checks, tests, git hook installer, review gate and ship script (see below). |
| `.githooks/` | Versioned git hooks, turned on by `scripts/install-hooks.sh`. |
| `.github/workflows/pr-review-record.yml` | Checks each PR has its review record. |
| `.github/workflows/tests.yml` | Runs `scripts/test.sh` on every PR. |

Each product folder holds:

| File | What it is for |
|---|---|
| `brand.json` | Machine-readable values: colors, fonts, logo paths, web tokens. Read by apps at build time. |
| `identity.md` | Audience, positioning, attributes, personality, names as written. |
| `voice.md` | How the product writes and speaks, with do and don't examples. |
| `style-guide.md` | How colors, type, logos and components are used. |
| `assets/` | Logos and icons referenced by brand.json and the docs, with source and license in a `SOURCE.md` beside them. |

New products follow the pattern in `products/motiv`.

This repo is public and holds only the published brand. Working notes, audits, research, competitor notes and plans stay in the vault folder named in `.emruz/project.toml`.

The logos, icons and marks in this repo are Emruz-owned and are not licensed for reuse. Consumers inside Emruz products may use them as the style guides describe.

## LAUNCH/

| Path | What it is |
|---|---|
| `LAUNCH/reviews/<branch>.md` | One review record per branch (repo-pr-review), `/` in the branch name written as `-`. Committed alone as the branch's last commit. |

Records hold only the header the review gate reads. The full records, and the repo's tier and rules audit that repo-pr-review reads, are in the vault.

## Development

After cloning, turn on the git hooks once:

```
scripts/install-hooks.sh
```

The pre-commit hook runs gitleaks on staged changes and stops a commit that stages an image or document carrying metadata; the pre-push hook refuses pushes to main or master and force pushes. `PROTECTED_BRANCHES` can add protected branches, never remove main or master. Needs python3 and gitleaks: `brew install gitleaks`.

Run the tests on every branch:

```
scripts/test.sh
```

It checks that every JSON file parses, every SVG is well-formed, every asset path in `brand.json`, the product docs, the root `README.md` and `shared.json` exists (root files name assets from the repo root, as `products/<product>/assets/...`, optionally after `./`, a github.com, www.github.com or raw.githubusercontent.com link into this repo (any ref), or `vendor/emruz-brand/`; `shared.json` is checked as its parsed string values, so escaped slashes count), and no image carries metadata (PNG text, time or EXIF chunks; JPEG EXIF, XMP or IPTC; SVG `<metadata>` or editor attributes) or C2PA content credentials (PNG `caBX` chunks, JPEG APP11 segments, or any `c2pa` namespace or element in an SVG). Image types it can't inspect fail. It then runs the image check below over every committed image, and self-tests that prove each check, the review gate, the git hooks and the ship script refuse bad input. CI runs it on every PR.

### Images

Copying, converting or generating an image can add metadata, so a clean source proves nothing. Any step that exports, copies or generates an image runs the image check on its output before it is committed:

```
python3 scripts/attribution_check.py binaries products/motiv/assets/logo-on-light.png
```

It refuses text, EXIF, XMP, IPTC and C2PA metadata in PNG, ICO, ICNS, JPEG, GIF, WebP and SVG files, tool stamps in PDF and Office files, and any comment in an SVG. Notes about the artwork go in the `SOURCE.md` beside it. The check never strips anything: export the file again from its source.

`scripts/ship-gate.sh`, `scripts/attribution_check.py`, `scripts/make_fixtures.py`, `scripts/test-attribution-images.sh`, `scripts/test-gate-hooks.sh`, `.githooks/pre-commit` and `.githooks/pre-push` are copies from emruz-kits. Make changes there first, then re-sync.

## Shipping

1. Each issue adds its `## vYY.MM.N` section to CHANGELOG.md, by hand, in its last code commit.
2. Run repo-pr-review on the branch and commit its record (`LAUNCH/reviews/<branch>.md`) alone.
3. From the branch, ship every version in it:

```
scripts/ship.sh v26.12.7
```

For a stack, list every version: `scripts/ship.sh v26.12.7 v26.12.8`. The script refuses versions that aren't the newest CHANGELOG sections, skip a number, aren't in the current month or already have a tag. It runs the review gate (`scripts/ship-gate.sh`, which also refuses untracked files), the tests and the attribution check (commits, tracked files, images, release notes and PR body), pushes, opens or updates the PR with the CHANGELOG sections and `Closes #N` for each `(#N,` or `(#N)` in their entry lines (a hex color such as `(#155DFC` is not an issue), waits for the checks, merges, then tags the merge commit and creates a GitHub Release per version. It stops at the first failure; rerun it after the fix.

Rollback: pushes to main are blocked, so a rollback is a revert on a branch and a PR. Consumers stay on their pinned tag; fix forward with a new release.

## shared.json

| Field | Meaning |
|---|---|
| `assistant_name` | The assistant's name in Motiv, Motiv Brain and the emruz.com chat. Currently `Odi`. |

`products/motiv/brand.json` still holds `assistant_name` until Motiv reads `shared.json`; it will be removed in a later release. New consumers read `shared.json`.

## brand.json fields

How and where each value is used, with contrast ratios, is in the product's style-guide.md.

| Field | Meaning |
|---|---|
| `customer` | Brand name as written. |
| `site` | Canonical URL. Empty means no page yet (Motiv Maestro). |
| `author`, `footer` | Author and footer text. Empty in every product today; usage not yet defined. |
| `assistant_name` | Motiv only, deprecated. Use `shared.json`. |
| `colors.primary` | Links, primary buttons, focus rings. |
| `colors.secondary` | Secondary accents. |
| `colors.accent` | Small highlights. Contrast limits per product are in its style-guide.md. |
| `colors.dark`, `colors.light` | Dark and light surfaces. |
| `colors.text` | Main text. On emruz.com: headings. |
| `colors.body` | Emruz only. Body copy, when it differs from `colors.text`. |
| `colors.muted` | Secondary text: captions and meta. |
| `colors.background` | Page background. |
| `fonts.heading`, `fonts.body` | `web`: web font family. `office`: fallback for Word, PowerPoint and email. |
| `logo.on_light`, `logo.on_dark` | Logo paths relative to the product folder. Empty means no logo file yet. |
| `shape.corner` | Corner style: `rounded` or `square`. |
| `web.radius`, `web.radius_large` | Border radius for small and large components. |
| `web.spacing` | Spacing scale in px. |
| `web.type_scale` | Font size / line height in px per text style. |
| `web.font_stack` | Full CSS font-family values with fallbacks. |
| `web.max_width` | Maximum content width. |
| `web.accent_on_light` | Motiv and Motiv Maestro. Accent shade that passes contrast as text on light backgrounds. |
| `web.accent_soft` | Motiv and Motiv Maestro. Light accent for highlights on dark; not on white. |

## Versions and tags

- One version for the whole repo: `vYY.MM.N` in CHANGELOG.md, where N counts the issues shipped that month.
- Each release is a git tag and a GitHub Release with the same name as its CHANGELOG section: CHANGELOG `v26.12.3` is tag `v26.12.3`.
- Older tags stay, with their Releases, so existing pins still resolve. Don't use them for new pins:
  - `v2026.12.3` is the same commit as `v26.12.3`.
  - `motiv-v2026.12.1` and `motiv-v2026.12.2` match CHANGELOG `v26.12.1` and `v26.12.2`.
- The newest Release is the latest brand. Consumers compare their pinned tag with it.

## Consuming

Consumers:

| Repo | How it reads the brand |
|---|---|
| emruz-website | Pins a release as the submodule; reads `products/emruz`. |
| motiv, motiv-brain | Pin a release as the submodule; read `products/motiv`. |
| motiv-maestro | Pins a release as the submodule; reads `products/motiv` today and moves to `products/motiv-maestro` with its pin to v26.12.11 or later. |
| emruz-kits, emruz-kb | Reference the brand in docs only; no submodule. |

Pin a release as a git submodule at `vendor/emruz-brand` and read the files at build time. Never fetch them at runtime: apps must work offline.

```
git submodule add https://github.com/Emruz/emruz-brand.git vendor/emruz-brand
git -C vendor/emruz-brand checkout v26.12.11
git add .gitmodules vendor/emruz-brand
```

Read `vendor/emruz-brand/shared.json` for shared values and `vendor/emruz-brand/products/<product>/brand.json` for product values (for example a JSON import in TypeScript).

To bump:

```
git -C vendor/emruz-brand fetch --tags
git -C vendor/emruz-brand checkout v26.12.11
git add vendor/emruz-brand
```

Check the newest release:

```
gh release view --repo Emruz/emruz-brand --json tagName --jq .tagName
```

When a release renames or removes a key, moves an asset, or changes a name or color, the CHANGELOG entry lists it and an issue is opened in each affected consumer repo.
