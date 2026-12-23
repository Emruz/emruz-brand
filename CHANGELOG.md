# Changelog

Releases are numbered vYY.MM.#: two-digit year and month, then the issue number within that month. The git tag and GitHub Release for each release use the same name (v26.12.3). Tags from before v26.12.4 in the v20YY.MM.# and motiv-v20YY.MM.# forms stay so existing pins resolve.

## v26.12.19
- Tier-only LAUNCH/repo-rules.md removed (#28, branch feature/28-remove-rules-stub, 2026-12-22): repo-pr-review reads the repo's tier and visibility from the vault since emruz-kits v26.12.14, so the stub is no longer needed. LAUNCH/ now holds only the review records. README no longer lists the file and says where the tier, the rules audit and the full review records are.
- Consumers: none. No brand.json or shared.json key, value or asset path changed. No follow-up issues.

## v26.12.18
- Emruz logo files and social voice (#30, branch feature/30-emruz-logo-social, 2026-12-22): new products/emruz/assets/ with emruz-wordmark.svg and emruz-mark.svg (the artwork emruz.com uses today, same paths and view boxes, in brand blue #155DFC), logo-on-light.png (#155DFC) and logo-on-dark.png (white), both 3078 x 856 px exports of the wordmark with transparent backgrounds, and SOURCE.md. brand.json logo.on_light and logo.on_dark, empty until now, point at the PNGs. style-guide.md section 4 covers the mark: brand blue on light, white on dark, and white on #155DFC for profile pictures (color approved by the owner), when to use the mark and when the wordmark, minimum size and clear space. voice.md has a new section 7, approved by the owner: rules for every social channel, tone, length and an example post for LinkedIn, X, YouTube, Instagram, Facebook and TikTok, and profile text for each. identity.md Proof rows and the check-in example in voice.md now list what Motiv sends as emruz.com/security does. README describes the folder.
- Consumers: emruz-website and emruz-kits. Two empty values get paths; no key was added, renamed or removed and no color changed. emruz-website can read its logo from products/emruz/assets instead of its own copy; follow-up issue in emruz-website. emruz-kits can build Emruz social images from the published brand; no follow-up issue.

## v26.12.17
- Review gate, git hooks and image metadata hard stop (#29, branch feature/29-gate-resync, 2026-12-22): scripts/ship-gate.sh, .githooks/pre-push and .githooks/pre-commit re-synced from emruz-kits v26.12.15. The gate now refuses untracked files and bad timeout settings, and says to merge main instead of rebasing when a PR is behind or in conflict; pre-push always protects main and master, and PROTECTED_BRANCHES can only add branches; pre-commit stops a commit that stages an image or document carrying metadata. New from emruz-kits: scripts/attribution_check.py, scripts/make_fixtures.py, scripts/test-attribution-images.sh and scripts/test-gate-hooks.sh. scripts/test.sh runs the image check over every committed image plus both self-tests, and a new Tests workflow runs scripts/test.sh on every PR. scripts/ship.sh runs the attribution check on commits, files, images, release notes and the PR body before the push, with four new cases in scripts/test-ship.sh. .emruz/project.toml has an [attribution] section.
- SVG comments removed (#29): products/motiv/assets/motiv-logo.svg (4), products/motiv/assets/motiv-tray.svg (1) and products/motiv-maestro/assets/maestro-logo.svg (3), because the image check refuses any SVG comment. The notes moved to the SOURCE.md beside each. The drawings are unchanged.
- Consumers: motiv, motiv-brain, motiv-maestro and emruz-website. The three SVG files change with no visual change; no brand.json or shared.json key, value, asset path or color changed. No follow-up issues.

## v26.12.16
- ship.sh no longer reads hex colors as issue numbers (#23, branch fix/23-hex-issue-numbers, 2026-12-19): changelog_issues in scripts/lib.sh takes an issue only from `(#N,` or `(#N)` in a section's entry lines, so a hex color in parentheses such as `(#155DFC to ...` is no longer read as issue 155 and closed by the ship PR. scripts/test-ship.sh adds two denial tests (hex colors beside real issues, and a section with only hex colors) that fail on the v26.12.15 lib.sh. README says which forms ship.sh reads.
- Consumers: none. No brand.json or shared.json key, value or asset path changed. No follow-up issues.

## v26.12.15
- check.py flags C2PA manifests (#21, branch fix/21-c2pa-check, 2026-12-19): the image metadata check now fails on content-credential manifests, which can carry tool attribution: PNG caBX chunks, JPEG APP11 (JUMBF) segments, including after 0xFF fill bytes, and any c2pa namespace, prefix or element in an SVG, inside <metadata> or not. scripts/test-check.sh adds six denial tests (PNG caBX, JPEG APP11, APP11 after fill bytes, SVG c2pa prefix, c2pa namespace under another prefix, default c2pa namespace) that fail on the v26.12.14 check.py. README describes the wider check.
- Consumers: none. No brand.json or shared.json key, value or asset path changed. No follow-up issues.

## v26.12.14
- Motiv icon on the Maestro blue tile (#22, branch feature/22-motiv-blue-tile, 2026-12-19): products/motiv/assets/motiv-logo.svg tile gradient is now blue #155DFC to navy #0F172B, the same as Motiv Maestro's, and the smile stroke is deep blue #1E3A8A, replacing violet #4F46E5 to #7C3AED with smile #6D5AE6. Headphones, pill and teal ear cups are unchanged; motiv-tray.svg is monochrome and unchanged. logo-on-light.png and logo-on-dark.png are re-exported (896 px, the tile only, no metadata). Approved by the owner beside Maestro's icon at 32 and 48 px; the two are now told apart by the glyph. products/motiv/style-guide.md gives the new icon colors and no longer says colors.secondary #4F46E5 comes from the icon; products/motiv-maestro/style-guide.md says the two icons share the tile. brand.json and shared.json values are unchanged.
- Consumers: motiv and motiv-brain regenerate their app icons from products/motiv/assets/motiv-logo.svg after a pin bump; emruz-website updates wherever it shows the Motiv logo. Follow-up issue in each of motiv, motiv-brain and emruz-website. No key, value or asset path changed.

## v26.12.13
- check.py root asset path forms (#20, branch fix/20-root-asset-forms, 2026-12-19): in the root README.md, asset paths after `./`, in a github.com or www.github.com (blob or raw) or raw.githubusercontent.com link into Emruz/emruz-brand (any ref, including a branch name with slashes), or after `vendor/emruz-brand/` are now checked, with the `products/...` part resolved from the repo root. shared.json is checked as its parsed string values instead of raw text, so JSON-escaped slashes are decoded and checked. scripts/test-check.sh adds a denial test for each form, a nested shared.json case and a passing case for all forms. README describes the wider check.
- Consumers: none. No brand.json or shared.json key, value or asset path changed. No follow-up issues.

## v26.12.12
- CLAUDE.md imports the Emruz rules (#17, branch feature/17-claude-md, 2026-12-19): new repo-root CLAUDE.md with three imports (../emruz-hub/rules/base.md, rules/projects/emruz-brand.md and rules/start.md), so Claude Code at the terminal loads the same rules as the Claude Project. The imports resolve only in a checkout next to emruz-hub; Claude Code asks once to approve them. README lists CLAUDE.md.
- Consumers: none. No brand.json or shared.json key, value or asset path changed. No follow-up issues.

## v26.12.11
- Motiv Maestro logo and app icon (#12, branch feature/12-maestro-icon, 2026-12-19): new products/motiv-maestro/assets/ with maestro-logo.svg (logo and app icon source), logo-on-light.png and logo-on-dark.png (896 px exports of the tile) and SOURCE.md (Emruz original artwork, all rights reserved). The mark is an M whose middle stroke is a teal check, white on a blue-to-navy tile (blue #155DFC to navy #0F172B), approved by the owner: same tile shape, white glyph and teal as Motiv's icon, told apart from it at 32 px by the blue tile and the M. brand.json logo.on_light and logo.on_dark now point at the PNGs. style-guide.md section 4 describes the files and use; section 1 keeps Maestro's icon gradient inside the icon. README pins examples to v26.12.11.
- App icon source for motiv-maestro's icon script: products/motiv-maestro/assets/maestro-logo.svg. SVG, square, width and height 1024 with viewBox 0 0 1024 1024; transparent outside the tile; the tile is 896 px at a 64 px inset with a 200 px corner radius, so the padding is built in; no text, fonts, images or external references (gradients only). Pass it to `tauri icon` as is (Tauri CLI 2 accepts square SVG with transparency).
- Consumers: motiv-maestro regenerates its app icons from the new source and can read logo.on_light and logo.on_dark; follow-up issue in motiv-maestro. No key, value or asset path changed for emruz-website, motiv or motiv-brain.

## v26.12.10
- Motiv Maestro brand folder (#13, branch feature/13-maestro-brand, 2026-12-19): new products/motiv-maestro with brand.json, identity.md, voice.md and style-guide.md, approved by the owner. Maestro inherits Motiv's colors, fonts and web values as they are; it has its own name ("Motiv Maestro", then "Maestro"), identity, voice and no assistant. brand.json uses products/motiv's key layout with the same values, customer "Motiv Maestro", empty site, author and footer, and empty logo paths; it has no assistant_name (shared.json holds it). The logo, app icon and assets/ folder come in v26.12.11. README lists the folder and the consumers, notes empty site and the accent keys Maestro shares, and pins examples to v26.12.10.
- Consumers: motiv-maestro reads products/motiv-maestro/brand.json instead of products/motiv/brand.json (same keys and values today); follow-up issue in motiv-maestro. No key, value or asset path changed for emruz-website, motiv or motiv-brain.

## v26.12.9
- check.py gaps from the #14 review (#16, branch fix/16-check-gaps, 2026-12-19): the JPEG metadata scan skips 0xFF fill bytes before a marker, so an EXIF segment after fill bytes is no longer missed; asset paths in the root README.md and shared.json are checked, resolved from the repo root (products/<product>/assets/...), and fail if missing or outside the repo. scripts/test-check.sh adds denial tests for both, plus passing cases for a clean JPEG with fill bytes and valid root paths. README describes the wider check.
- Consumers: none. No brand.json or shared.json key, value or asset path changed. No follow-up issues.

## v26.12.8
- Public repo holds published brand only (#18, branch feature/18-public-cleanup, 2026-12-18): working notes, inputs, panel and audit notes, planned features, competitor notes and code-path references moved out of products/emruz and products/motiv identity, voice and style-guide docs into the vault folder; products/motiv/audit.md and assets/audit/ removed; LAUNCH/repo-rules.md cut to the tier repo-pr-review reads, with LAUNCH/ruleset-main.json and LAUNCH/license-checklist.md removed; review records in the repo hold only the header the gate parses (feature-14-review-gate.md trimmed), with full records in the vault; .emruz/project.toml added (tenant emruz, slug emruz-brand); products/motiv/assets/SOURCE.md records the logo source and licence; README says the repo is public, brand only, and the marks are not licensed for reuse. Earlier CHANGELOG entries no longer link private repos or name vault paths; consumer follow-ups are named by repo only.
- Consumers: none. No brand.json or shared.json key, value or asset path that a build reads changed. Docs that linked products/motiv/audit.md or assets/audit/ no longer resolve; none found in consumers.

## v26.12.7
- Review gate and ship script (#14, branch feature/14-review-gate, 2026-12-17): LAUNCH/repo-rules.md (tier) from repo-rules-audit. repo-pr-review installed: scripts/ship-gate.sh, .githooks/pre-commit (gitleaks) and pre-push (no pushes to main, no force pushes), scripts/install-hooks.sh and the pr-review-record workflow. New scripts/check.py (JSON parses, SVGs well-formed, asset paths exist, no image metadata), scripts/test.sh with self-tests, and scripts/ship.sh (gate, tests, PR, merge, tag and Release per version). README documents LAUNCH/, development and shipping.
- Consumers: none. No brand.json, shared.json, asset or path changes. No follow-up issues.

## v26.12.6
- emruz.com body font and text colors (#10, branch fix/10-emruz-body-font, 2026-12-13): products/emruz/brand.json body font is Source Sans 3 (fonts.body.web and web.font_stack.body), as on emruz.com since its v26.12.4; new colors.body #4A5565 (body copy); colors.muted is now #6A7282 (captions and meta), matching style-guide.md. style-guide.md says Source Sans 3, self-hosted as woff2, and maps colors.text, colors.body and colors.muted to the site tokens. README brand.json fields list colors.body.
- Consumers: emruz-website reads products/emruz (bumps its pin and checks body font and colors, follow-up issue in emruz-website). colors.muted changed value; colors.body is new. Motiv is not affected.

## v26.12.5
- Motiv asset paths (#8, branch fix/8-motiv-asset-paths, 2026-12-13): products/motiv/style-guide.md paths now point at assets/logo-on-light.png, assets/motiv-logo.svg and assets/motiv-tray.svg in the repo. README assets row updated.
- Consumers: none (docs only). No follow-up issues.

## v26.12.4
- Release tags in the vYY.MM.N form (#6, branch feature/6-short-tags, 2026-12-13): tags and GitHub Releases now use the CHANGELOG name. v26.12.3 tagged on 9b13a2e (same commit as v2026.12.3) and marked latest. README "Versions and tags" and the pinning examples use v26.12.3; older tags (v2026.12.3, motiv-v2026.12.1, motiv-v2026.12.2) and their Releases stay.
- Consumers: no file changes. Pins on v2026.12.3 still resolve; new pins use v26.12.3. Unblocks the motiv-brain brand pin.

## v26.12.3
- Shared assistant name, emruz.com brand, releases and consumer README (#3, branch feature/3-shared-assistant, 2026-12-13): added shared.json with assistant_name "Odi" for Motiv, Motiv Brain and emruz.com; added products/emruz (brand.json, identity.md, voice.md, style-guide.md) from the approved Emruz brand, with identity.md changed so Odi is the emruz.com chat bot (owner, 2026-12-13); README documents the files, brand.json fields, tag scheme and how to pin. Tag scheme is now repo-wide (v2026.12.3). products/motiv/brand.json keeps assistant_name for now, deprecated.
- Consumers: emruz-website reads shared.json and products/emruz. Motiv and Motiv Brain should switch to shared.json (follow-up issues in motiv and motiv-brain). No breaking changes.

## v26.12.2
- Motiv Odi pills (PR #2, branch brand/motiv-odi-pills, 2026-12-10): products/motiv/style-guide.md and voice.md updated so the Odi pills, label and recording panel tabs match what was built.

## v26.12.1
- Motiv brand (PR #1, branch brand/motiv-2026-12-09, 2026-12-09): products/motiv added with brand.json, identity.md, voice.md, style-guide.md and assets (motiv-logo.svg, motiv-tray.svg, logo-on-dark.png, logo-on-light.png).
