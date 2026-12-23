# Emruz web style guide

Status: approved by owner, 2026-11-28; mark color approved 2026-12-22.

## 1. Palette
| Token | Hex | Role | Use | Don't |
|---|---|---|---|---|
| --color-primary | #155DFC | Links, primary buttons, logo on light, focus rings | Every product and service page | Large background fills behind body text |
| --color-primary-dark | #1447E6 | Hover and pressed state for primary | Buttons, links on hover | |
| --color-primary-light | #EFF6FF | Tinted sections, selected rows | Section backgrounds, callouts | Text color |
| --color-accent | #9810FA | Small highlights only: badges, one gradient stop | Hero gradient end, "new" badges | Body text on it below 18px unless white |
| --color-dark | #0F172B | Footer, dark bands | Footer, dark hero | |
| --color-text | #101828 | Headings | | |
| --color-body | #4A5565 | Body copy | On white and #F9FAFB | On dark backgrounds |
| --color-muted | #6A7282 | Captions, meta | On white only (4.84:1) | Lighter than this on white |
| --color-muted-on-dark | #99A1AF | Footer text | On #0F172B (6.85:1) | On white (2.6:1, fails) |
| --color-surface | #F9FAFB | Alternate sections, cards | | |
| --color-border | #E5E7EB | Card and input borders | | |
| States | #DC2626 error, #16A34A success, #D97706 warning | Form and status messages | Always with an icon or text, not color alone | |

In brand.json: colors.text is --color-text (#101828, headings), colors.body is --color-body (#4A5565, body copy) and colors.muted is --color-muted (#6A7282, captions and meta).

**One brand blue.** Use --color-primary everywhere, so the ecosystem reads as one brand. Product identity comes from each product's logo and name, not a second button color.

**Avoid these pairs (fail contrast).**
| Pair | Ratio | Fix |
|---|---|---|
| #F3E8FF text on #AD46FF | 3.49:1 | Use white text on #9810FA (5.54:1), or darken the band to #8200DB |
| White text on #2B7FFF | 3.76:1 | Use #155DFC (5.25:1) for that band |

**One source of colors.** Apps read these tokens from brand.json and point their theme at them, so a color changes in one place.

## 2. Type
- Headings: Outfit, weight 600. Body: Source Sans 3, weight 400; 500 for buttons and labels. Both open source (SIL OFL), self-hosted as woff2 files. Fallback stack: `system-ui, -apple-system, "Segoe UI", Arial, sans-serif`.
- Scale (size / line height, px):
  | Role | Mobile | Desktop |
  |---|---|---|
  | Display (home hero) | 36/44 | 48/56 |
  | h1 | 30/38 | 36/44 |
  | h2 | 24/32 | 30/38 |
  | h3 | 20/28 | 20/28 |
  | h4 | 18/26 | 18/26 |
  | Body | 16/24 | 16/24 (18/28 for lead paragraphs) |
  | Small | 14/20 | 14/20 |
  | Caption | 12/16 | 12/16 |
- Line length: 60 to 75 characters for body copy (max-w-prose).

## 3. Layout
- Corners: 8px for inputs, buttons and small cards; 12px for large cards and panels; full pill for tags and badges only.
- Spacing scale (px): 4, 8, 12, 16, 24, 32, 48, 64, 80, 96. Section padding 64 on desktop, 48 on mobile.
- Content width: 1280px max container; 768px for reading pages (articles, legal).
- Density: airy for marketing pages; compact tables and lists in admin and portal pages.

## 4. Logo use
- The Emruz wordmark is drawn in currentColor: --color-primary on light backgrounds, white on --color-dark. No other colors.
- Clear space: the height of the wordmark's "E" on every side; around the mark, a quarter of its height. Minimum wordmark height: 20px on screen.
- Product marks (Motiv logo) appear on their own product pages and next to the product name, never in place of the Emruz wordmark in the header.
- Don't: recolor, stretch, add shadows or gradients, or place it on a busy photo.
- The mark is the three strokes of the wordmark's "E". It follows the same color rule: --color-primary on light backgrounds, white on --color-dark.
- Which one to use: the wordmark wherever it can be at least 20px high and there is room for its shape (3.6 times as wide as it is high): headers, footers, decks, documents and social images. The mark where the space is square or too small for the wordmark: profile pictures, favicons and app tiles. Minimum mark size: 16px.
- Profile pictures: the white mark on a solid --color-primary background (5.25:1), centered, at most 60% of the picture's width so a round crop never cuts it.
- Don't put the mark and the wordmark side by side; the wordmark already contains the mark.
- Files: `assets/emruz-wordmark.svg` and `assets/emruz-mark.svg` (vector, blue; set the fill to white for dark), `assets/logo-on-light.png` (blue) and `assets/logo-on-dark.png` (white), both with transparent backgrounds.

## 5. Imagery and icons
- Icons: Lucide line icons, 2px stroke, 16 to 24px, in --color-body or --color-primary.
- Images: real product screenshots of Motiv, Motiv Brain and the kits, with no real names or data in them. No stock photos of people at laptops, and no generic AI art (glowing brains, robots, circuit boards).
- Alt text: say what the screenshot shows and why it matters ("Motiv summary of a call, with action items"). Decorative icons get empty alt or aria-hidden.

## 6. Accessibility
- Body text 4.5:1 minimum and large text 3:1, checked on every new pair.
- Focus: a 2px --color-primary ring with 2px offset on every interactive element; never remove outlines without replacing them.
- Links in body text are underlined; color alone isn't enough.
- Touch targets at least 44 by 44px on mobile.
- Motion: transitions 150 to 200ms; honor prefers-reduced-motion by turning off non-essential animation.
- Never use color alone for status; pair it with text or an icon.
