<!-- schema: brand-voice/1 -->
# Voice and tone: Motiv Maestro

Status: approved by owner, 2026-12-19. Follows identity.md. Inherits the Emruz voice (products/emruz/voice.md): its traits, vocabulary, mechanics and banned list apply to Maestro unless changed here. Motiv's "Couldn't…" rule for errors applies too (products/motiv/voice.md). This file adds what is Maestro's own.

## 1. Voice traits
### In control, not restrictive
- Do: say what one click does and how to undo or stop it.
- Example [invented]: "Stop all sending for [tenant]. Queued actions stay queued."

### Accountable, not bureaucratic
- Do: every status names who, what and when.
- Example [invented]: "Approved by you, 14:32. Sent 14:33 through [connector]."

### Careful, not slow
- Do: lead with the decision the user needs to make, then the detail.

### Plain and calm, not alarmist
- Do: give the exact reason for a hold or block. No alarm words.
- Before [invented]: "Warning! This message violates policy!"
- After [invented]: "Held: outside the send window (9:00 to 17:00, recipient's time)."
- Keep as written (good example): "Nothing to approve yet. The queue arrives in a later release." (UI)

## 2. Person
- No self-reference in the app or the daily summary email: state facts ("Held: …", "Sent …").
- "Maestro" by name only in docs and settings. "We" stays for Emruz.

## 3. Tone by situation
| Situation | Tone | Length | Example |
|---|---|---|---|
| Approval card | Neutral, complete | Tenant, connector, recipient, content, check results | Buttons "Approve" and "Reject" |
| Hold or block | Factual, names the rule | One line | "Held: [rule]" or "Blocked: [rule]" [invented] |
| Kill switch | Direct, says the scope | Button plus one-line confirmation | "Stop [connector]", "Stop everything"; the confirmation names what stops [invented] |
| Errors | What happened, what to do | Up to two sentences | "Couldn't connect to [connector]. Check the account in Settings." [invented] |
| Inbound replies and mentions | Labeled untrusted | One line plus the text | "Reply (untrusted text) to [action]" [invented] |
| Daily summary email | Counts first, then exceptions | Short list | "[n] sent, [n] held, [n] blocked." [invented] |

Not covered yet: website, sales pages, social posts, release notes.

## 4. Vocabulary (additions)
| Use | Instead of |
|---|---|
| queue | inbox, outbox |
| approve, reject | accept, confirm, deny |
| hold (a rule may clear it later) | pause, delay |
| block (it will not send) | deny, fail |
| kill switch (docs); "Stop" (buttons) | pause all, emergency stop |
| connector | integration, account link |
| tenant | client, workspace, org |
| audit log | history, activity feed |
| sent, posted | delivered, published |

## 5. Mechanics
As in the Emruz voice.

## 6. Banned words and AI tells
The Emruz list applies in full. Maestro additions:
| Word or phrase | Why |
|---|---|
| "autopilot", "set and forget", "hands-free" | Every action needs a click |
| "guaranteed delivery", "spam-proof" | Unprovable; providers decide delivery |
| "compliant" | Maestro checks rules at send time; it can't certify compliance |
| "AI agent sends", "your agent will send" | Agents draft and queue; only Maestro sends |

## 7. Microcopy patterns
As in the Emruz voice. Buttons start with a verb ("Approve", "Reject", "Stop everything"). Holds and blocks always name the rule.
