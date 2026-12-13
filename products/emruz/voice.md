# Voice and tone: Emruz (emruz.com)

Status: approved by owner, 2026-12-04, with the five proposed bans added. Follows identity.md (approved 2026-12-04).
Samples read: src/app/page.tsx (home), src/app/motiv/page.tsx, src/app/kits/page.tsx, src/app/motiv/brain/page.tsx, src/content/products.ts, kits.ts, brain.ts (branch feature/114-brain-page, 2026-12-04).

## 1. Voice traits
### Private, not paranoid
- Means: say exactly what stays on the device and what leaves it, in facts a reviewer can check.
- Do: name the data (audio, transcript text, licence check) and where it goes. Offer the data-flow detail.
- Don't: use fear, breach stories or competitor bashing. Don't say "100% private" or "nothing ever leaves" when a licence check does.
- Before: "Otter-style notes, without giving a cloud service your audio." (motiv/page.tsx)
- After: "Meeting notes without sending your audio to anyone's cloud."

### Plain, not dumbed down
- Means: short sentences, exact terms the buyer already uses (MCP, local model, transcript, vault).
- Do: one idea per sentence; verbs over nouns; define a term once on first use.
- Don't: vague verbs ("understood", "put it to work") or marketing nouns ("solution").
- Before: "Your meetings, recorded, transcribed and understood, without sending your audio anywhere." (motiv/page.tsx)
- After: "Record, transcribe and summarize your meetings on your own computer."

### Proven, not promised
- Means: every claim has a source; anything not shipped is labeled planned, with no dates.
- Do: "planned", "coming soon", "being built". Show the proof next to the claim (screenshot, policy, statement).
- Don't: present planned features as working; claim customers, numbers or certifications Emruz does not have.
- Before: "Emruz kits put it to work: Claude skills that check releases and make technical decisions, with your project context in hand." (page.tsx; the context comes from Motiv Brain, which is not released)
- After: "Emruz kits check the work: Claude skills that test releases and record technical decisions. With Motiv Brain (coming soon), they will start with your project context."

### Independent, not corporate
- Means: one founder builds and supports this; say so where it matters and answer "what if you stop?" plainly.
- Do: first person plural "we" for Emruz is fine; state limits honestly.
- Don't: imply a team, a support desk or scale Emruz does not have.
- Keep as written (good example): "Places are limited because one person supports the first release." (brain.ts)

## 2. Tone by situation
| Situation | Tone | Length | Example |
|---|---|---|---|
| Onboarding | Calm, step by step | One sentence per step | "Add {url} to Claude and sign in with your Emruz account. No files to copy." (kits/page.tsx) |
| Empty states | Helpful, next step first | One line plus a button | "No meetings yet. Start a recording to see it here." [invented example] |
| Errors | Plain, no blame, what to do | Up to two sentences | "Too many tries. Please wait an hour and try again." (brain/page.tsx) |
| Success | Short, confirms what happened | One line | "Your place is reserved. We'll email you before we charge your card." [invented example] |
| Billing and pricing | Exact, nothing hidden | Price, period, renewal, cancel | "Renews every month until you cancel. Cancel any time." (products.ts) |
| Security and data | Factual, checkable | As long as needed, in lists | "Pro checks in with emruz.com using only your subscription ID and a random device ID." (products.ts) |
| Sales pages | Direct, specific, no hype | Headline under 10 words; body 2 to 3 sentences | "Every new AI chat starts from zero. Yours won't have to." (brain/page.tsx) |
| Support replies | Personal, first name, own the issue | Short paragraphs | "Thanks for the details. The licence check failed because..." [invented example] |
| Release notes | What changed and why it matters | One line per change | "Speaker names now carry over from the meeting invite." [invented example] |

## 3. Vocabulary
| Use | Instead of |
|---|---|
| use | leverage, utilize |
| on your computer, on your device | on-prem, edge (for individuals) |
| local model | on-device AI, offline AI (unless offline is literal) |
| cloud provider (the AI you pick) | third party, vendor (in Motiv copy) |
| summary, action items | insights, intelligence |
| memory, vault | knowledge graph, second brain (except quoting a user) |
| planned, coming soon | will, launching (without a planned label) |
| buy once, subscribe | perpetual, recurring |
| Product names | As in identity.md: Emruz, Motiv, Motiv Pro, Motiv Brain, Emruz kits, Release Kit, Founder Kit, Marketing Kit, Product Kit, Kit Pass (Emruz Kit Pass on first mention), Free Kit |

Define on first use per page: MCP ("the standard AI tools use to connect to other apps"), local model, vault.

## 4. Mechanics
- Headings and buttons: sentence case ("Join the waiting list", "Get Pro"). Product names keep their capitals.
- Contractions: yes on sales pages, FAQs and UI ("isn't", "you'll"); no in legal text and the security statement.
- Spelling: US English. "license", not "licence" (brain.ts and the brain page currently use "licence").
- Numbers: numerals for all figures; "$9 a month", not "$9/mo"; "8 GB". No dates for unreleased products.
- Dates and times: "December 4, 2026"; times with a time zone ("9 am PT").
- Oxford comma: no, matching current copy ("summaries, action items and answers"), unless needed for clarity.
- Punctuation: no em dashes (owner preference); no exclamation marks in UI; arrows "→" only on text links.
- Reading level: grade 8 to 10 for sales pages; technical terms allowed when defined.
- Inclusive language: "you" and "people", no gendered defaults; "allowlist"/"blocklist".

## 5. Banned words and AI tells
Starting list copied from the kit's default (ai-tells.md):

| Word or phrase | Why |
|---|---|
| unlock, unleash, supercharge, turbocharge | Hype verbs that promise without saying what changes |
| seamless, seamlessly, effortless | Claims nothing can back; name the step that went away |
| elevate, empower, revolutionize, transform | Vague outcome; say the result |
| leverage (as a verb), utilize | Use "use" |
| robust, cutting-edge, state-of-the-art, best-in-class, world-class | Unprovable superlatives |
| game-changer, next-level, paradigm shift | Cliche |
| synergy, holistic, end-to-end (unless literal) | Jargon without content |
| solution (for a product) | Name the product or what it does |
| delve, tapestry, realm, landscape, testament, embark, journey (figurative) | Common in generated text; read as machine-written |
| "In today's fast-paced world", "In an ever-evolving landscape" | Throat-clearing openers |
| "It's not just X, it's Y" | Formula contrast |
| "Whether you're A or B" | Formula address |
| Rule of three by habit | Lists of three with no evidence for each |
| Em dashes | Owner preference: none anywhere, not only as sentence joints |
| "Let's dive in", "Here's the thing", "Buckle up" | Chatty filler |
| Emoji as bullets in product UI | Noise; reads generated |
| Ending with a question to the reader on every page | Formula close |

Added by the owner, 2026-12-04:
| Word or phrase | Why |
|---|---|
| "100% private", "completely private", "nothing ever leaves" | Licence checks and optional cloud summaries do leave; say exactly what does |
| Competitor names in headlines ("Otter-style") | Ties the brand to a competitor and invites a comparison we can't control; use names only in sourced comparisons |
| "understood", "put it to work", "in hand" (as outcomes) | Vague; say what the user gets |
| "AI-powered" | Every competitor says it; say what the AI does |
| "secure" without a specific | Unprovable on its own; name the control |

## 6. Microcopy patterns
- Buttons: verb first, says what happens ("Download Motiv", "Reserve my place", "Buy Annual"). Not "Submit", "Click here".
- Errors: what happened, why if known, what to do. "That kit is not on sale." needs a next step: "That kit is not on sale. See the kits on sale below."
- Confirmations: name the thing and the next event ("We'll email you when Motiv Brain is ready").
- Empty states: say what will appear and how to make it appear, with one button.
- Tooltips: one sentence, no period if a fragment, never essential information.
- Links: say where they go ("Read the Motiv privacy policy →"), never "Learn more" alone.

## Samples read
Home: hero, products, Better together, privacy, For businesses, FAQ. /motiv: header, overview, privacy, Free vs Pro, Brain teaser, plans. /kits: header, overview, how it works, prices, notices, FAQ. /motiv/brain: header, intro, what it will do, example, privacy, together, founder's offer, waiting list, notices, FAQ (brain.ts).
