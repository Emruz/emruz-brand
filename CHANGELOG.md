# Changelog

Releases are numbered vYY.MM.#: two-digit year and month, then the issue number within that month. The git tag for each release is v20YY.MM.# with the same numbers.

## v26.12.3
- Shared assistant name, emruz.com brand, releases and consumer README (#3, branch feature/3-shared-assistant, 2026-12-13): added shared.json with assistant_name "Odi" for Motiv, Motiv Brain and emruz.com; added products/emruz (brand.json, identity.md, voice.md, style-guide.md) from the approved vault brand, with identity.md changed so Odi is the emruz.com chat bot (owner, 2026-12-13); README documents the files, brand.json fields, tag scheme and how to pin. Tag scheme is now repo-wide (v2026.12.3). products/motiv/brand.json keeps assistant_name for now, deprecated.
- Consumers: emruz-website reads shared.json and products/emruz (Emruz/emruz-website#101). Motiv and Motiv Brain should switch to shared.json (Emruz/motiv#69; Motiv Brain follow-up). No breaking changes.

## v26.12.2
- Motiv Odi pills (PR #2, branch brand/motiv-odi-pills, 2026-12-10): products/motiv/style-guide.md and voice.md updated so the Odi pills, label and recording panel tabs match what was built.

## v26.12.1
- Motiv brand (PR #1, branch brand/motiv-2026-12-09, 2026-12-09): products/motiv added with brand.json, identity.md, voice.md, style-guide.md, audit.md and assets (motiv-logo.svg, motiv-tray.svg, logo-on-dark.png, logo-on-light.png).
