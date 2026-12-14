# Changelog

Releases are numbered vYY.MM.#: two-digit year and month, then the issue number within that month. The git tag and GitHub Release for each release use the same name (v26.12.3). Tags from before v26.12.4 in the v20YY.MM.# and motiv-v20YY.MM.# forms stay so existing pins resolve.

## v26.12.5
- Motiv asset paths (#8, branch fix/8-motiv-asset-paths, 2026-12-13): products/motiv/style-guide.md paths now point at assets/logo-on-light.png, assets/motiv-logo.svg, assets/motiv-tray.svg and assets/audit/logo-at-32px.png. Added products/motiv/assets/audit/logo-at-32px.png (copied from the Motiv vault) with SOURCE.md. audit.md points at the new file and marks the vault assets/brand folder as outside this repo. README assets row updated.
- Consumers: none (docs and an audit image only). No follow-up issues.

## v26.12.4
- Release tags in the vYY.MM.N form (#6, branch feature/6-short-tags, 2026-12-13): tags and GitHub Releases now use the CHANGELOG name. v26.12.3 tagged on 9b13a2e (same commit as v2026.12.3) and marked latest. README "Versions and tags" and the pinning examples use v26.12.3; older tags (v2026.12.3, motiv-v2026.12.1, motiv-v2026.12.2) and their Releases stay.
- Consumers: no file changes. Pins on v2026.12.3 still resolve; new pins use v26.12.3. Unblocks Emruz/motiv-brain#55.

## v26.12.3
- Shared assistant name, emruz.com brand, releases and consumer README (#3, branch feature/3-shared-assistant, 2026-12-13): added shared.json with assistant_name "Odi" for Motiv, Motiv Brain and emruz.com; added products/emruz (brand.json, identity.md, voice.md, style-guide.md) from the approved vault brand, with identity.md changed so Odi is the emruz.com chat bot (owner, 2026-12-13); README documents the files, brand.json fields, tag scheme and how to pin. Tag scheme is now repo-wide (v2026.12.3). products/motiv/brand.json keeps assistant_name for now, deprecated.
- Consumers: emruz-website reads shared.json and products/emruz (Emruz/emruz-website#101). Motiv and Motiv Brain should switch to shared.json (Emruz/motiv#69; Motiv Brain follow-up). No breaking changes.

## v26.12.2
- Motiv Odi pills (PR #2, branch brand/motiv-odi-pills, 2026-12-10): products/motiv/style-guide.md and voice.md updated so the Odi pills, label and recording panel tabs match what was built.

## v26.12.1
- Motiv brand (PR #1, branch brand/motiv-2026-12-09, 2026-12-09): products/motiv added with brand.json, identity.md, voice.md, style-guide.md, audit.md and assets (motiv-logo.svg, motiv-tray.svg, logo-on-dark.png, logo-on-light.png).
