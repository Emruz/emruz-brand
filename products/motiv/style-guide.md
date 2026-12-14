# Style guide: Motiv (web and app)

Status: approved by owner, 2026-12-09 (body font: Source Sans 3, owner 2026-12-09; Odi pills and recording panel tabs in section 5, owner 2026-12-10). Follows audit.md owner decisions (2026-12-09) and identity.md. Inherits the Emruz style guide (emruz-website/marketing/brand/style-guide.md, read in place) for layout, spacing and type scale. Decks use the Office fonts in brand.json.

## 1. Palette
| Token | Hex | Role | Use | Don't |
|---|---|---|---|---|
| --color-primary | #155DFC | Buttons, links, key headings (Emruz master) | White text on it; links on white or #EFF6FF | Large areas behind body text on dark (3.40:1 on #0F172B) |
| --color-secondary | #4F46E5 | Indigo from the icon; secondary buttons | White text on it | Next to primary in the same button group; the Odi pills and label (use #0F172B) |
| --color-accent | #14B8A6 | Motiv's teal: the icon, highlights on dark | On #0F172B (7.16:1); shapes on dark | Text or thin lines on white (2.49:1) |
| --color-accent-on-light | #0F766E | Teal for text and small marks on light | On white (5.47:1) and #EFF6FF (5.03:1) | |
| --color-accent-soft | #5EEAD4 | Light teal (icon) | Highlights on #0F172B (12.05:1) | On white |
| --color-dark | #0F172B | Footer, dark bands | White text (17.83:1) | |
| --color-light | #EFF6FF | Tint for cards and rows | Text #101828 (16.31:1), muted (6.94:1) | |
| --color-text | #101828 | Body text | On white, light | |
| --color-muted | #4A5565 | Captions, secondary text | On white (7.56:1) | |
| --color-background | #FFFFFF | Page | | |
Icon gradient (#4F46E5 to #7C3AED, ear cups #5EEAD4 to #14B8A6) stays inside the icon only. Violet #7C3AED is not a UI color (audit §3: Jamie and Fireflies use violet).

Changed from the extracted brand.json (originals): primary was #4F46E5 (now #155DFC, audit: replace); secondary was #7C3AED (now #4F46E5, audit: replace). The accent keeps #14B8A6 (audit: refresh) and gains the shade token #0F766E for use on light backgrounds.

### Contrast
| Foreground | Background | Ratio | Needs | Result |
|---|---|---|---|---|
| #FFFFFF | #155DFC | 5.25:1 | 4.5:1 | pass |
| #155DFC | #FFFFFF | 5.25:1 | 4.5:1 | pass |
| #155DFC | #EFF6FF | 4.82:1 | 4.5:1 | pass |
| #FFFFFF | #4F46E5 | 6.29:1 | 4.5:1 | pass |
| #0F766E | #FFFFFF | 5.47:1 | 4.5:1 | pass |
| #0F766E | #EFF6FF | 5.03:1 | 4.5:1 | pass |
| #14B8A6 | #FFFFFF | 2.49:1 | 3:1 | FAIL: use #0F766E instead |
| #14B8A6 | #0F172B | 7.16:1 | 4.5:1 | pass |
| #5EEAD4 | #0F172B | 12.05:1 | 4.5:1 | pass |
| #155DFC | #0F172B | 3.40:1 | 4.5:1 | large text and shapes only |
| #101828 | #FFFFFF | 17.75:1 | 4.5:1 | pass |
| #4A5565 | #FFFFFF | 7.56:1 | 4.5:1 | pass |

## 2. Type
- Headings: Outfit 600; body: Source Sans 3 400, 500, 600 and 700 (owner, 2026-12-09). Both are open source (SIL OFL). Body stack: "Source Sans 3", system-ui, -apple-system, "Segoe UI", Arial, sans-serif.
- Why not Geist: it is the default font of v0 and Next.js templates and is read as an AI-template tell. Source Sans 3 is already bundled in the app, so marketing and app now match. Original value: Geist. Whether Emruz as a whole moves off Geist is a question for the panel.
- Type scale (Emruz): display 48/56, h1 36/44, h2 30/38, h3 20/28, h4 18/26, body 16/24, small 14/20, caption 12/16.
- Odi's answers in the app: body size, with sources in small, muted.
- The app already uses Source Sans 3; no app change needed.

## 3. Layout
Radius 8 px (cards, buttons), 12 px (large cards), pill for chips and the Odi pills (section 5); spacing 4, 8, 12, 16, 24, 32, 48, 64, 80, 96; max width 1280 px; generous white space with #F9FAFB section bands. As Emruz.

## 4. Logo use
- Files: assets/logo-on-light.png (896 px; works on light and dark because the tile carries its own background), assets/motiv-logo.svg (source), assets/motiv-tray.svg (menu bar).
- Clear space: at least 1/4 of the icon's width on every side.
- Minimum size: 32 px; it is legible at 32 px (assets/audit/logo-at-32px.png). Below 32 px, use assets/motiv-tray.svg.
- Placement: beside "Motiv" set in Outfit 600; the Emruz wordmark leads in the site header.
- Don't: recolor, change the gradient, stretch, add shadows or effects, put it on a busy photo, or crop the tile.

## 5. Odi in visuals
- Odi label: "Odi" in Outfit 600, white on #0F172B (17.83:1), pill radius, 20 px high, 12 px text; no icon, no hover, not focusable. It marks who is talking: on each of Odi's answers, the "Thinking" line and the live nudges list. Always the text "Odi" (panel, 2026-12-09; size, owner 2026-12-10).
- Avatar: none (panel, 2026-12-09: four vetoes on the microphone character). Revisit only with a separate, simple mark after buyer testing.
- Odi pills (owner, 2026-12-10; replaces the 2026-12-09 launcher spec): navy #0F172B pills, 28 px high, padding about 6 x 12 px, Outfit 600 at 13 px, white text, a white Lucide message-circle icon (14 px) before the text. Hover state and a #155DFC focus ring with a 2 px offset; no shadow. The pill radius is the named "launcher" exception to the 8 px button radius. Kept compact so they don't take space from the content.
  - "Ask Odi": icon plus "Ask Odi", heads the open Odi pane. No other chat icon in the pane.
  - "Odi": icon plus "Odi", the launcher while the pane is closed, fixed bottom right; tooltip "Ask Odi (⌘J)", accessible name "Ask Odi"; focus returns to it when the pane closes; aria-expanded and aria-controls set. Lists it floats over get bottom padding.
- Recording screen panel (owner, 2026-12-10): two pill tabs at the top, Notes and Odi, the same size and at least 72 px wide. Filled when the section shows (Notes: white with a 1.5 px #101828 border and #101828 text; Odi: navy with white text), outlined when hidden (1 px gray border; Notes text muted, Odi text navy). Each tab turns its section on or off; both on stack with a draggable divider; turning off the last one collapses the panel. Collapsed, the panel is a narrow strip with the same two pills stacked: Notes outlined with #101828 text, Odi navy. Under the tabs, each section has only a one-line muted subheader (the linked meeting; the model, with new chat and history buttons); no section titles or extra chat icons.
- Example questions, shown as suggested-question chips: the owner's three (voice.md §2).

## 6. Imagery and icons
- Product screenshots of current app screens; the owner names which (audit). Show real UI with invented, clearly fictional meeting content. No real client names.
- Illustration: none beyond the icon. No generic AI imagery (glowing brains, robots, abstract renders).
- Icons: Lucide, 2 px stroke, currentColor.
- Alt text: say what the screenshot shows ("Odi answering 'What commitments did I make this week?' with links to three meetings").

## 7. Accessibility
- Focus: 2 px ring in #155DFC with a 2 px offset; on dark, #5EEAD4.
- Links: #155DFC, underlined on hover and always in body text.
- Targets: at least 44 x 44 px.
- Motion: no auto-playing animation; respect prefers-reduced-motion. Live nudges appear without motion.
