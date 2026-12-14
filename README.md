# emruz-brand

Shared brand config for Emruz products. This repo is the source of truth: consumers read it, they never copy or hard-code its values.

## Layout

| Path | What it is |
|---|---|
| `shared.json` | Values shared by every product. Read it for anything not specific to one product. |
| `products/emruz/` | The Emruz brand on emruz.com. Source: the approved vault brand (tenants/emruz/projects/emruz-website/marketing/brand, approved 2026-12-04). |
| `products/motiv/` | Motiv and Motiv Brain. |
| `CHANGELOG.md` | Releases, newest first. |

Each product folder holds:

| File | What it is for |
|---|---|
| `brand.json` | Machine-readable values: colors, fonts, logo paths, web tokens. Read by apps at build time. |
| `identity.md` | Audience, positioning, attributes, personality, names as written. |
| `voice.md` | How the product writes and speaks, with do and don't examples. |
| `style-guide.md` | How colors, type, logos and components are used. |
| `audit.md` | Audit of the existing brand and the owner's decisions (Motiv only). |
| `assets/` | Logos, icons and audit images referenced by brand.json and the docs. Copied files record source and license in a `SOURCE.md` beside them. |

New products follow the pattern in `products/motiv`.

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
| `site` | Canonical URL. |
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
| `web.accent_on_light` | Motiv only. Accent shade that passes contrast as text on light backgrounds. |
| `web.accent_soft` | Motiv only. Light accent for highlights on dark; not on white. |

## Versions and tags

- One version for the whole repo: `vYY.MM.N` in CHANGELOG.md, where N counts the issues shipped that month.
- Each release is a git tag and a GitHub Release with the same name as its CHANGELOG section: CHANGELOG `v26.12.3` is tag `v26.12.3`.
- Older tags stay, with their Releases, so existing pins still resolve. Don't use them for new pins:
  - `v2026.12.3` is the same commit as `v26.12.3`.
  - `motiv-v2026.12.1` and `motiv-v2026.12.2` match CHANGELOG `v26.12.1` and `v26.12.2`.
- The newest Release is the latest brand. Consumers compare their pinned tag with it.

## Consuming

Pin a release as a git submodule at `vendor/emruz-brand` and read the files at build time. Never fetch them at runtime: apps must work offline.

```
git submodule add https://github.com/Emruz/emruz-brand.git vendor/emruz-brand
git -C vendor/emruz-brand checkout v26.12.3
git add .gitmodules vendor/emruz-brand
```

Read `vendor/emruz-brand/shared.json` for shared values and `vendor/emruz-brand/products/<product>/brand.json` for product values (for example a JSON import in TypeScript).

To bump:

```
git -C vendor/emruz-brand fetch --tags
git -C vendor/emruz-brand checkout v26.12.3
git add vendor/emruz-brand
```

Check the newest release:

```
gh release view --repo Emruz/emruz-brand --json tagName --jq .tagName
```

When a release renames or removes a key, moves an asset, or changes a name or color, the CHANGELOG entry lists it and an issue is opened in each affected consumer repo.
