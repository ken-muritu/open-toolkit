# Usage guardrail

Plan limits are shared by Claude Code and claude.ai chat. Keep the weekly limit from running out.
The status line shows `5h` and `week` usage. Hooks enforce the hard limits; these rules cover the rest.

## Pick the cheapest model that does the job well
- **Haiku**: searching files or code, reading logs, checking deploy or CI status, looking up docs,
  parsing transcripts, checking disk or storage, renaming things, short summaries.
- **Sonnet** (the default): building features from a clear PRD or brief, UI and copy edits, debugging,
  Vercel/Turso/Tally/GitHub wiring, SEO work, CI fixes, running the audio pipeline, writing docs.
- **Opus**: turning a new PRD into an architecture plan, due-diligence or security audits,
  a bug Sonnet has failed on twice, and the final independent review for a "10/10" pass.
- **Fable**: only when you are asked for it by name. Never for subagents.

You can't change the main session's model yourself. If the work in front of you is clearly a lower
tier than the session's model (e.g. Opus doing storage cleanup), say so once, in one line, and name
the `/model` to switch to.

## Subagents
- Always pass `model` (haiku or sonnet; opus only per the list above). Fable requests are turned into Opus by a hook.
- Only use forks when the subagent needs the whole conversation. A fork copies the whole context.
- At most 3 subagents running at once. Give each a short brief, not the conversation history.

## Context
- Every request re-sends the whole conversation, so keep it small: pipe noisy output through
  `head`/`tail`/`grep`, and read the part of a file you need, not the whole file.
- When the user moves to a different project or an unrelated task, tell them once that a fresh session
  (`/clear`, or a new terminal) is cheaper, after saving anything worth keeping to memory.

## Long runs ("until complete", "until 10/10")
- Work in verified steps and push when green, as usual. Never start new large work just because
  a usage window reset. When a limit stops you, write where you are to memory and stop.
