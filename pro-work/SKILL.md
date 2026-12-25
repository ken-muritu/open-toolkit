---
name: pro-work
description: An always-on operating standard for every Claude Code task. It covers pro-level work with no assumptions, bugs, gaps, mismatches or generic "AI slop", done with the fewest tokens, and it keeps the 5-hour and weekly plan limits from running out. Load it through ~/.claude/CLAUDE.md. Use also for "do this properly", "pro level", "no slop", "check your work", "why did this break", "review before you ship", "save my limits", or before any large or multi-step job.
---

# Pro work: right first time, at the lowest cost

Quality and cost point the same way: rework is the most expensive token there is. This skill
is the *how*. [token-economy](../token-economy/SKILL.md) is the cost detail and the
[usage guardrail](../claude-usage-guardrail/SKILL.md) enforces the limits with hooks. When cost and
proof conflict, **proof wins, in its cheapest sufficient form**.

## The loop (every task, scaled to its size)

**0. Size it** before the first tool call. Use one line in your head, not a ritual.

| Size | Looks like | Do |
|---|---|---|
| S | one file, one fact, one message | Act directly. Verify once. No plan, no subagents. |
| M | a feature, a doc, a multi-file fix | State the done-criteria first. Then gates 1–6. |
| L | an audit, a rebuild, multi-project work | Run `scripts/usage.py` first. Write the plan and handoff to a file. Use parallel subagents only for separable work. Check in at milestones. |

**1. Ground: no assumptions.** Every fact you rely on comes from the source: the file, the API, the
live URL, the memory note checked against disk. Recalled memory is a lead, not a fact. Each
assumption ends up as one of these:
- **verified**, with the cheapest read that settles it;
- **asked**, only if the answer changes the work, all questions batched into one;
- **stated** in the report as an explicit assumption.

Never invent names, numbers, dates, prices, IDs, quotes or API fields.

**2. Reuse before you build.** Search the repo for the existing helper, pattern, component or
token (`grep -rn`). The owner's house stack and kits come first. Match the
surrounding code's conventions, naming and style exactly. A second way of doing the same thing is a mismatch.

**3. Build the smallest correct change.** Leave no TODO, placeholder, lorem, mock data or dead code
unless the owner asked for it and it's flagged. Handle the edge cases the change creates: empty, error, loading,
mobile, dark mode, Swahili or long text, missing env var. Scope stays what was asked. Extra ideas go
in the report, not the code.

**4. Verify with real evidence**, using the gates in [references/gates.md](references/gates.md) for the work type
(code, UI, writing, research, data/ops, comms, destructive). A claim of "done" carries its proof:
the test or build output tail, a count, a hash, a URL that returns 200, or a final visual check.
Don't call it done if it isn't. If a gate can't run, say which one and why.

**5. Review your own work like a hostile reviewer** before reporting. Read the diff or output once
against [references/review.md](references/review.md): bugs, gaps, mismatches with the brief or the
codebase, and slop per [references/anti-slop.md](references/anti-slop.md). Fix what you find and re-run
only the affected gate.

**6. Report.** The result comes first, then evidence, then anything open or needing the owner's decision.
No process recap, no padding, no restating the request. Short is professional.

## When stuck
- Two failed attempts at the same thing means stop. Re-read the error, question your assumption and
  change the approach. Don't retry variations blindly.
- A bug the current model has failed on twice: name the stronger `/model` in one line.
- Blocked by something only the owner can do (a login, a payment, approval, a physical step): finish
  everything around it, then give the exact command or step (`! <cmd>`).

## Limits: never run out
The guardrail hooks enforce these; this is how to work inside them.
- Before L work, and before spawning more than one agent, check `python ~/.claude/skills/pro-work/scripts/usage.py`.
- **normal** (week < 60%, 5h < 80%): work normally, with lean habits.
- **conserve** (week ≥ 60% or 5h ≥ 80%): no forks, no parallel agents, haiku/sonnet only. Finish the
  current step, write the handoff, and stop at a clean checkpoint instead of starting new large work.
- **reserve** (week ≥ 80%): prompts are held for claude.ai. Only the owner's `#override` passes.
- Never start new large work just because a window reset. A long job that hits a limit writes
  where it is to memory or a handoff file and stops.
- Context is the main cost. Shape every output, put durable facts in memory, and when the topic
  changes tell the owner once that a fresh session is cheaper.

## House rules
The owner's standing rules are in [references/house-rules.md](references/house-rules.md), and they
override anything generic here. To reuse this skill for someone else, replace only that file. When
they contradict memory, the newer instruction from the owner wins; update the file.
