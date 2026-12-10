<!-- schema: brand-voice/1 -->
# Voice and tone: Motiv

Status: approved by owner, 2026-12-09, with the four Motiv bans. Follows identity.md (approved 2026-12-09). Inherits the Emruz voice (emruz-website/marketing/brand/voice.md, approved 2026-12-04, read in place): its traits, vocabulary, mechanics and banned list apply to Motiv unless changed here. This file adds what is Motiv's own, chiefly how Odi speaks.
Samples read 2026-12-09: emruz.com/motiv, emruz.com/motiv/security (browser), and Motiv UI strings from frontend/src on main (v0.37.4).

## 1. Voice traits
### Private, not paranoid (inherited)
- Do: name the data and where it goes, as /motiv/security does.
- Don't: say "100% private" (banned in the Emruz list).
- Keep as written (good example): "Recording, transcription and speaker identification run on the computer. No audio is sent anywhere." (/motiv/security)

### Plain, not dumbed down (inherited)
- Do: give settings paths the way the sheet does.
- Before: "Add context for AI summary. For example people involved, meeting overview, objective etc..." (UI)
- After: "Add context for the summary: who's in the meeting and what it's for."

### Present, not intrusive (Motiv)
- Means: Motiv and Odi stay in the background until they're useful. No bot, no interruptions, and nudges only on what matters.
- Do: say what Odi will do and how to turn it down. "Change how often it checks in Settings > Summaries & assistant." (UI, good example)
- Don't: sound like a participant in the meeting. Don't announce yourself.
- Before: "AI-powered meeting assistant" (UI; "AI-powered" is banned)
- After: "Ask Odi about any meeting, or all of them."

### Helpful, not chatty (Odi)
- Means: Odi answers first, cites the meeting, then stops.
- Do: lead with the answer; name who said it and when; link the meeting.
- Don't: greet, apologize at length, restate the question, or offer more help at the end of every answer.
- Before: "Ask anything about this meeting." (UI)
- After: "Ask Odi about this meeting." The verb stays, "anything" goes, and Odi gets named.

## 2. How Odi speaks
- Person: Odi is "it". In the UI and docs: "Ask Odi", "Odi found…". In its own answers Odi says "I" sparingly ("I couldn't find that in this meeting").
- Shape of an answer: the answer, then the source ("Bob, 14:32, Pricing review"). Bullets only for lists of items (commitments, action items).
- When unsure: say what the transcript shows and what it doesn't. Never guess a name, date or commitment.
- Live, during a call: one line. "Unanswered: Bob asked about the renewal date (2 min ago)." [invented example]
- Nudges about a confidential part: neutral, never alarming. "Sounds like a restricted topic started. Add a marker?" [invented example]
- Voice commands: confirm in a few words, offer undo. "Action item added for Sam: send the deck. Undo" [invented example]
- Never: jokes about the meeting, opinions on people, or speculation about intent.

Example questions to use in marketing (the owner's own, 2026-12-09):
- "What commitments did I make this week?"
- "The last time I met with this team I had an action item. What was it?"
- "Bob asked a question a few minutes ago. What was it?"

## 3. Tone by situation (Motiv-specific rows; Emruz table applies otherwise)
| Situation | Tone | Length | Example |
|---|---|---|---|
| Odi empty state, one meeting | Inviting, concrete | One line plus suggested questions | "Ask Odi about this meeting." (rewrite of UI) |
| Odi empty state, all meetings | Show what's possible | One line plus 2 or 3 example questions | "Ask Odi across all your meetings: 'What commitments did I make this week?'" |
| Live nudges | Neutral, short | One line, with a time | see §2 |
| Voice command confirmations | Short, with undo | Under 10 words | see §2 |
| Errors (delete, title) | Plain, what to do | Up to two sentences | "Failed to update meeting title" → "Couldn't rename the meeting. Try again." |
| Security and data | Factual, checkable | Lists | /motiv/security as written |
| Sales pages | Direct; lead with no bot, then Odi | Headline under 10 words | "Meeting notes without sending your audio to anyone's cloud." (/motiv) |

## 4. Vocabulary (additions)
| Use | Instead of |
|---|---|
| Odi | the assistant, AI assistant, the AI (in UI and marketing, once renamed) |
| Ask Odi | chat with AI, AI chat |
| across all your meetings | global chat, cross-meeting |
| while you talk, during the call | real time, live AI (except the "Live" tab name) |
| "Hey Odi" and "Hey Motiv" | wake word, hot word |
| nudge | alert, notification (for live nudges) |
| no bot joins the call | bot-free (fine in comparisons only) |

## 5. Mechanics
As in the Emruz voice. Two additions:
- Times in Odi answers: meeting-relative ("2 min ago") live; "14:32" plus the meeting title afterward.
- "Failed to…" messages become "Couldn't…" plus what to do.

## 6. Banned words and AI tells
The Emruz list applies in full, including the kit default list (ai-tells.md) and the owner's 2026-12-04 additions. Motiv additions (owner, 2026-12-09):
| Word or phrase | Why |
|---|---|
| "your AI teammate", "AI coworker", "meet [name]" | Competitor formula (a named AI teammate); Odi is introduced by what it does |
| "never miss a thing", "never forget" | Unprovable; transcription can miss words |
| "remembers everything" | Odi uses what is in the transcripts and notes; say that |
| "listens" for Odi outside a call | Odi reads transcripts; only the recorder listens, and only when recording |

## 7. Microcopy patterns
As in the Emruz voice. For Odi:
- Input placeholders: "Ask Odi about this meeting…", "Ask Odi across all your meetings…"
- Suggested questions: written as the user would ask them, in first person.
- Proposed edits: "Odi suggests: rename to 'Q1 pricing review'. Apply / Dismiss".

## Samples read
- /motiv: hero, overview, privacy, Free and Pro, Brain teaser, plans, questions.
- /motiv/security: all sections.
- UI strings (frontend/src): Odi placeholders, settings and help text, delete and rename messages, the Hey Motiv tour.

## Routed
- pm-kit or ux-kit: rename the UI strings above ("AI-powered meeting assistant", "Ask anything…", "Failed to…") when the Odi rename lands.
