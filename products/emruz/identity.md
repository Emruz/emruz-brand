# Brand identity: Emruz (emruz.com)

Status: approved by owner, 2026-12-04.
Scope: the Emruz brand on emruz.com, led by the software (Motiv, Motiv Brain, Emruz kits). Services (vCISO, GRC, assessments, managed security) sit under the same brand as a secondary line.

## Audience
- Primary: "individuals and very small businesses (1 to 10 people): founders, sole proprietors, consultants and developers who use AI tools daily and care about privacy" (icp.md).
- Sharpest entry point today: consultants and small firms whose clients ban meeting bots and cloud transcription (gtm.md positioning A; panel A1).
- Secondary: US companies of roughly 100 to 1,000 employees without a full-time CISO, in audited sectors (profile.md).

## Positioning
For consultants, founders and small firms who handle confidential work with AI tools, Emruz makes the software that keeps your meetings, memory and checks on your own computer, unlike cloud note takers and vendor-held AI memory, because recording, transcription and memory run locally and only text you choose ever leaves.
- Category, alternative and audience: gtm.md, competitors.md.
- "Meetings ... on your own computer": sourced (products.ts, Motiv privacy section).
- "Memory ... on your own computer": proposal until Motiv Brain ships (brain.ts marks it planned).
- "Checks": the kits run inside the user's Claude; whether any kit output leaves the device depends on Claude, not Emruz. [proposal: wording to confirm]

## Attributes
| Is | Is not | Why |
|---|---|---|
| Private | Paranoid | The buyer's veto holder wants facts about data flow, not fear (panel: privacy check held on proof in all 3 accounts) |
| Plain | Dumbed down | Buyers are technical founders and consultants; they want exact terms, short sentences |
| Proven | Promised | No customers yet; every claim needs a source, and planned features are labeled planned (panel: proof was the top reason to hold) |
| Independent | Corporate | One founder; say so, and answer "what if you stop?" up front (10 of 12 panelists asked) |
| Practical | Hyped | Sold on time saved and a fast first result (icp.md committee table) |

## Personality
Emruz talks like a senior practitioner who builds tools for people like himself: direct, specific, calm about risk, honest about limits. It shows its work (data flows, endpoints, sources), admits what is not built yet, and never pressures. It is warm in a practical way: it answers the question the buyer is afraid to ask.

| Scale (1 to 5) | Score |
|---|---|
| Formal 1 to casual 5 | 3 |
| Serious 1 to playful 5 | 2 |
| Reserved 1 to bold 5 | 3 |
| Expert 1 to approachable 5 | 3 |

## Names (as written)
- Emruz (company). Never EMRUZ in body text.
- Motiv; Motiv Pro (paid plan). Never "Motiv AI".
- Motiv Brain (two words, both capitalized). Never "Brain" alone in headings; "Brain" alone is fine after first use on a page.
- Emruz kits (lowercase "kits" as the family); single kits capitalized: Release Kit, Founder Kit, Marketing Kit, Product Kit.
- Kit Pass (owner, naming panel 2026-12-06, #139): the bundle of every kit. "Emruz Kit Pass" on first mention on a page and at checkout (ConvertKit is now Kit, kit.com); "Kit Pass" after that. Under the name: "Every kit, including packs added later." On buy-once and lifetime prices: "Buy once, keeps working." Never "All kits".
- Free Kit (same panel, #139): 2 to 3 free skills from every kit, free with an account. Always capitalized. Card line: "2 to 3 skills from every kit, free with an account." Single skills are still "free skills", never "testing kit". Which skills are free comes from emruz-kits access.yml.
- Odi (owner, 2026-12-13): the emruz.com chat bot, the same assistant as in Motiv and Motiv Brain. Read the name from shared.json. Capital O, rest lowercase; never "ODI" or "Odi AI". No other assistant or feature persona names.

## Proof (claims the brand can make today)
| Claim | Source |
|---|---|
| Motiv records Teams, Zoom and Google Meet with no bot, on macOS, Windows and Linux | src/content/products.ts |
| Recordings, transcripts and voiceprints never leave the machine; only transcript text goes to a cloud provider the user picks | products.ts, motivPrivacy |
| No analytics; Pro checks in with only a subscription ID and a random device ID | products.ts, motivPrivacy |
| Lifetime Pro keeps working after support ends | products.ts, motivPlans |
| Prices: Motiv Pro $9 / $99 / $299; kits $49 to $79, all kits $149 | products.ts, kits.ts |
| Motiv Brain is planned, with no date; memory in plain Markdown in git, local model always installed | brain.ts |
| No customers, reviews or published results yet | kits.ts (kitResults empty), profile.md |
Not claimable yet: customer counts, ratings, time-saved figures, audits or certifications, "works with every AI tool".

## Motiv Brain claims (owner, 2026-12-04)
Nothing ships except `brain init`, so every Brain claim is presented as in development, never as available.

Firm (accepted ADRs or design doc; describe as "in development"):
- Local-first: notes as plain Markdown files on your computer, in an Obsidian-compatible vault you own.
- Encrypted: index encrypted at rest, keys in the OS keychain, backups leave only encrypted; GitHub or the cloud never sees plaintext, including file names.
- Recovery key shown once and verified before setup finishes.
- A local model is always installed. Cloud models (OpenAI, Claude, Groq, OpenRouter, Ollama, custom) are optional.
- Content marked local-only is never sent to a cloud model.
- Cited answers with source and date; flags gaps, stale pages and contradictions.
- Separate workspaces per company or role, each with its own privacy defaults.
- Works alone or with Motiv; one shared model download; removing either leaves the other working.
- Support answers from a local copy of the help content; nothing goes to Emruz unless you choose Ask Emruz and see what is sent.
- Hardware: 8 GB memory and 5 GB disk minimum; 16 GB and 15 GB recommended.

Planned (say "planned", no specifics): twins per role that answer and draft as you would; earned autonomy with zones, drafts-only by default, kill switch and audit trail; Send to brain from Motiv meetings; phone app with an end-to-end encrypted relay.

Keep off the site: the Motiv Brain name until the trademark check is done; pricing, tiers and bundling; performance numbers; twin accuracy; Windows availability; home server hardware.
Exception (owner, 2026-12-04): the live /motiv/brain page keeps the Motiv Brain name, post-launch prices and the founder's reservation as they are; the owner accepts the trademark and pricing risk.
Not in the owner's firm list: kits writing to or reading from the Brain vault. Treat as planned.

## Audit answers
No audit.md exists. The 2026-11-28 style guide records the owner's decisions (one brand blue, two contrast fixes, one color source); this identity changes none of them.

## Open questions
- Does the brand lead with the software and keep services as a secondary line, as above?
- Wording for what the kits keep local (they run in Claude).

## Inputs read
icp.md (2026-11-29), profile.md (2026-11-29), competitors.md, gtm.md, panel/results.md (2026-12-03), pricing-motiv-brain.md (2026-12-02), brand-profile.md and style-guide.md (2026-11-28), src/content/products.ts, kits.ts, brain.ts. Missing: audit.md, pricing.md, offer.md.

## Routed
- founder-kit: brand-audit not run; pricing.md for Motiv and kits missing.
- pm-kit: data-flow sheet and local-only lock are needed to back the "Private, not paranoid" and "Proven" attributes.
