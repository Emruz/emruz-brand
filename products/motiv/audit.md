# Brand audit: Motiv (2026-12-09)

Mode: full (own product). Sources: brand.json and brand-profile.md (2026-12-09); the Motiv vault assets/brand folder (logo files, extract-motiv.json; outside this repo); emruz.com/motiv and emruz.com/motiv/security, read 2026-12-09; the Emruz brand (emruz-website/marketing/brand, read in place); founder icp.md, gtm.md and competitors.md; home pages of Granola, Jamie, Otter and Fireflies, read 2026-12-09.

## 1. Validity
- **Consistency:** /motiv uses the Emruz palette (#155DFC primary, #0F172B dark, #EFF6FF tint) and Outfit with Geist. The Motiv icon brings indigo #4F46E5, violet #7C3AED and teal #14B8A6, which appear nowhere else on the page. The app UI uses neutral greys and Source Sans 3. That makes three color systems and two body fonts across Motiv's surfaces.
- **Contrast (contrast.py on brand.json):** every pair passes except accent #14B8A6 on white, at 2.49:1 against a 3:1 large-text and shape threshold. White on #14B8A6 is also 2.49:1. Passing alternatives: #0F766E on white is 5.47:1 (passes 4.5:1); #0D9488 on white is 3.74:1 (passes 3:1 only).
- **Guide conflicts:** there is no Motiv guide. Against the Emruz guide (brand.json, 2026-11-28): Emruz primary is #155DFC and secondary #4F46E5. The extracted Motiv brand.json uses #4F46E5 as primary.
- **Logo quality:** the SVG source exists; the PNG is 896 px after trimming. The icon carries its own tile, so one file works on light and dark. At 32 px the headphones, microphone and smile stay readable (assets/audit/logo-at-32px.png). There is no Motiv wordmark.
- **Fit with positioning and ICP:** gtm.md positioning A is for "solo advisers whose clients ban meeting bots". The /motiv audience line reads "Built for consultants, managers, salespeople and anyone in regulated or confidential work", which is broader and names salespeople, who are outside the first segment. The hero line, "Meeting notes without sending your audio to anyone's cloud.", fits.

## 2. Staleness
- Dated trends: none found. The icon gradient is used once, on the icon only.
- AI tells: none of the filler list appears in the /motiv copy read (no "unlock", "seamless", "elevate" or "delve"). The icon is hand-built vector, not AI imagery.
- Visuals behind the product: /motiv shows no product screenshots. The owner should confirm which app screens are current before any are added.
- Copy off voice: the emruz-website voice.md applies. /motiv reads plainly and specifically, with concrete settings paths on the security sheet, and no breaks were found in the sampled lines.

## 3. Competitor overlap
| Competitor | Primary look (from home page screenshot) | Overlap with Motiv |
|---|---|---|
| Granola | Dark green and cream, serif display type, "The AI notepad for back-to-back meetings" | None on color. Granola's "Without a meeting bot." claim overlaps Motiv's no-bot message |
| Jamie | White page, violet-purple buttons, "The meeting intelligence platform you can trust." | **Hue overlap**: Jamie's violet sits close to Motiv's #7C3AED and #4F46E5. It is also the nearest bot-free competitor |
| Otter | White page, blue buttons, sans headline | **Hue overlap** with Emruz #155DFC (blue primary) |
| Fireflies | Dark purple hero, violet buttons, "Meet Fred" mascot | **Hue overlap** with Motiv violet; a friendly character mark, like Motiv's smiling microphone |
Reading: violet-indigo is crowded among meeting-AI tools, with Jamie and Fireflies both there. Blue is crowded too (Otter), but blue is already the Emruz master brand. The teal ear cups are the one color no competitor shown uses.

## 4. Elements
| Element | Current | Finding | Evidence | Recommendation | Owner decision |
|---|---|---|---|---|---|
| primary | brand.json #4F46E5 (icon); site #155DFC | Two primaries in use; violet-indigo overlaps Jamie and Fireflies | §1 consistency, §3 | **replace**: #155DFC, the Emruz master primary already live on /motiv. Motiv as an Emruz product | Approved 2026-12-09: Motiv is an Emruz product; #155DFC |
| secondary | #7C3AED | Used only in the icon gradient; overlaps Jamie and Fireflies | §3 | **replace**: #4F46E5, the Emruz secondary and the icon's indigo, linking icon and site | Approved: #4F46E5 |
| accent | #14B8A6 | Fails 3:1 on white (2.49:1); the one hue no competitor uses | §1 contrast, §3 | **refresh**: keep #14B8A6 in the icon and on dark (12.05:1 for #5EEAD4 on #0F172B); use #0F766E (5.47:1) for teal on white | Approved |
| dark | #0F172B | Passes; shared with Emruz | contrast.py | keep | Approved: keep |
| light | #EFF6FF | Passes; shared with Emruz | contrast.py | keep | Approved: keep |
| text | #101828 | 17.75:1 | contrast.py | keep | Approved: keep |
| muted | #4A5565 | 7.56:1 | contrast.py | keep | Approved: keep |
| heading font | Outfit | Consistent on the site | extract | keep | Approved: keep |
| body font | Geist (site); Source Sans 3 (app) | Two body fonts | §1 consistency | **refresh**: Geist for marketing; route the app font question to ux-kit | Changed 2026-12-09: Source Sans 3 for Motiv (Geist is an AI-template tell; the app already uses Source Sans 3). Emruz-wide font to the panel |
| logo | Smiling microphone with headphones, gradient tile | Distinctive, legible at 32 px, vector source; friendly mark sits near Fireflies' mascot style but not its shape | §1 logo, §3 | keep | Approved: keep |
| wordmark | None; Emruz wordmark plus "Motiv" set in Outfit | Fine for an Emruz product | §1 logo | keep | Approved: keep |
| imagery | No product screenshots | Buyers can't see the product | §2 | **refresh**: add current app screenshots (owner names the screens) | Approved |
| iconography | Lucide line icons, 2 px | Consistent | extract | keep | Approved: keep |
| corner style | Rounded, 8 and 12 px, pills | Consistent with Emruz | extract | keep | Approved: keep |
| tagline | "Meeting notes without sending your audio to anyone's cloud." | Fits positioning A | §1 fit | keep | Approved: keep |
| assistant (Odi) | Not in the brand. The app calls it "Assistant" and the wake phrase is "Hey Motiv" (chat/hey.rs); the rename to Odi is not on main yet | Fireflies gives its assistant a name and a face ("Meet Fred", home hero); Motiv's assistant is the main Pro feature and answers across all meetings (chat/global.rs) and live during a call (chat/live.rs, chat/hey.rs) | §3, code | **new element**: give Odi a prominent, named place in the brand (identity, voice, style guide) | Owner, 2026-12-09: Odi should have a more prominent presence. What sets it apart is asking across all meetings, not one: "what commitments did I make this week?", "the last time I met with this team I had an action item, what was it?", "Bob asked a question a few minutes ago, what was it?" Full list in odi-capabilities.md: also voice commands, live nudges, proposed edits with undo, chat memory. Owner wants both wake phrases, "Hey Motiv" and "Hey Odi" (pm-kit). Avatar for Odi: ask the panel |
| voice | Emruz voice.md; audience line names salespeople | Audience line broader than the segment | §1 fit | **refresh**: audience line aimed at advisers and confidential work; add how Odi speaks | Approved |

## Routed
- pm-kit: rename Assistant to Odi in the app; accept both wake phrases, "Hey Motiv" and "Hey Odi" (owner, 2026-12-09).
- ux-kit: app primary color (neutral shadcn defaults vs brand).
- ip-kit: none found. Fireflies' "Fred" mascot and Motiv's smiling microphone differ in form; no name conflict seen.
- founder-kit: none. The audience line follows gtm.md.

## Open questions
- Brand architecture: Motiv as an Emruz product (recommended here), or a standalone palette from the icon? The recommendations above assume the first.
- Author and footer for brand.json.
- Which app screens are current, for screenshots.
