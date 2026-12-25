# Anti-slop: what generic AI output looks like, and the fix

Slop is output that could have been written for anyone. The fix is always the same: **use the real
material** (the owner's facts, the client's words, the actual data, the matched inspiration) and cut what
doesn't carry information.

## Writing
| Slop | Fix |
|---|---|
| Openers and closers: "In today's fast-paced world", "Great question", "I hope this helps", "Let me know if…" | Start with the point. End when it's made. |
| Puffery: "seamless", "robust", "cutting-edge", "unlock", "elevate", "empower", "game-changer", "delve", "leverage" (as a verb), "tapestry", "journey" | A plain, specific claim, or delete it. |
| Hedged mush: "it may potentially help to some extent" | State it, or state the uncertainty once, with its reason. |
| Rule-of-three padding and symmetrical bullet lists made up to fill space | Only the items that exist. One is fine. |
| Invented specifics: fake stats, quotes, testimonials, client names, "studies show" | Real, sourced numbers only. Otherwise leave it out or mark it unknown. |
| An em-dash in every sentence, emoji headers, bold on every phrase | Normal punctuation. Bold only what must be scanned. |
| Restating the question; summarising what you're about to say | Remove it. |
| Kenyan context ignored (USD-only prices, US spelling for local audiences, no M-Pesa) | KES first, local channels (WhatsApp, M-Pesa), local register; Swahili or Sheng where the audience uses it. |

## Design
| Slop | Fix |
|---|---|
| Purple-to-blue gradient hero, glassmorphism cards, a three-feature icon grid, stock "happy team" photos | The brand's own tokens and photos; layout taken from the matched inspiration. |
| Centred everything with huge padding; a CTA below the fold | House standard: compact header, centred hero, CTA above the fold. |
| Placeholder logos, avatars and "John Doe" testimonials; fake counters | Real content, or the section is hidden until real content exists. |
| Too many accents and type sizes | One accent, a defined type scale, consistent spacing tokens. |
| Carousels drawn in code that ignore the inspiration (a batch drawn that way was rejected) | One series per real inspiration, matched exactly (fonts, assets, format), approved before building the rest. |

## Code
| Slop | Fix |
|---|---|
| A new helper that duplicates an existing one | Reuse the existing helper (grep first). |
| Comments narrating the obvious; banner comments; leftover console.logs | Comment only on the non-obvious *why*. |
| try/catch that swallows errors; `any` everywhere; magic numbers | Typed, explicit errors; named constants. |
| Speculative abstraction, config for one case, unasked features | The smallest change that meets the brief. |
| A README that oversells or lists features that don't exist | Describe what's really there, and how to run it. |

## Audio, voice and music (ElevenLabs / Suno)
| Slop | Fix |
|---|---|
| Default stock voice and a generic "uplifting corporate" music bed | Voice and music chosen per brand or brief, with a saved preset per project. |
| Robotic delivery: no pauses, wrong stress on Kenyan names and Swahili words | A pronunciation dictionary, punctuation and tags for pacing, and a listen-through of the final audio. |
| Prompts naming real artists or songs | Describe the genre, tempo, instruments and mood instead; it's also required by the terms. |
| Unlabelled AI media | Platform AI labels on, and credits stated. |
