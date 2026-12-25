---
name: token-economy
description: Rules for doing full-quality work with the fewest tokens in Claude Code sessions. Applies to EVERY task (load it through ~/.claude/CLAUDE.md). Use also for "token minimization", "save tokens", "why is this session so expensive", or when planning subagents, image/PDF work, monitoring or large outputs.
---

# Token economy (quality first, then cost)

Written 2026-11-06 after a due-diligence pass. Every rule saves tokens without removing a check.
If a rule ever conflicts with verifying the work, **verification wins**: do the check, but in the
cheapest form that still proves the result.

## Why tokens grow (the model)
1. The whole context is sent again on every turn. A 5 KB tool output costs once to read and then
   again on every later turn until compaction. **Big outputs early in a session are the main cost.**
2. Images are about 1–1.6k tokens each. A PDF read as pages is images. Screenshots add up fast.
3. Each subagent starts cold and rebuilds context. A fork copies the whole parent context.
4. Polling loops repeat the same context for no new information.
5. Long replies cost output tokens and stay in the context afterwards.

## Rules

### Tool output
- Shape output before it reaches the context: `| tail -n 20`, `head`, `grep -c`, `wc -l`, `--quiet`,
  `jq` with selected fields, `cut`. Never dump whole logs, listings, HTML or JSON.
- Read files with `offset`/`limit` or `grep -n` first. Never re-read a file that is already in
  context, or one you just edited.
- Text from PDFs: `pdftotext -layout f.pdf - | grep/sed`. Read PDFs as images only when the layout
  itself matters.
- Put independent calls in one message. Put repetitive mechanical steps (more than about 3 similar calls) into one
  script that prints a short summary.

### Images
- Downscale before viewing: `convert in -resize 800x800\> /tmp/x.jpg`. Compare many images on one
  contact sheet (`montage -geometry 300x300+4+4`) instead of reading each one.
- Check results with numbers first (dimensions, alpha coverage, file size, md5). Look at the
  image only for judgments that need eyes (bad cutouts, the wrong person removed), and on a sheet.
- Browser: prefer `get_page_text`/DOM reads over screenshots. Take a screenshot only to judge visuals.

### Subagents
- Spawn one only for separable work that really runs in parallel, or when the user asks.
- Give it a self-contained brief: paths, facts already known, constraints, done-criteria, and the
  output format. **Ask for a report of 15 lines or fewer, with details written to a file.**
- Choose the model by the task: haiku for lookups and file moves, sonnet for most building and
  writing, opus for hard judgment or design. Never use fork for a small task (it copies the whole context).
- Only one agent drives the browser, and only one runs heavy CPU/RAM work.

### Waiting
- Run long jobs in the background and let the notification wake you. Do not poll.
  For status, read `tail -1` of a progress log, not full listings.

### Memory and compaction
- Write durable facts to memory once, then read the memory instead of rediscovering the facts.
- Write handoff state to a file (paths, IDs, what's done) so a compaction or a new session can resume cheaply.
- `/compact` at natural milestones; the claude-usage-guardrail skill handles model routing and limits.

### Replies
- Lead with the result, then any blockers or decisions. No recap of the work process, and no repeating what the user said.
- Ask a question only when the answer changes the work. Batch questions in one AskUserQuestion.

## Due diligence ("nothing guessed or assumed")
- Every fact behind an action is checked on this machine or in a primary source first: run the
  read-only command, read the file or the installer, or check the official docs. Do this before
  installing, deleting, configuring or answering.
- Read every third-party install script before running it. Measure disk usage before writing to it.
  Look in your notes and skills for a prior fix before inventing one.
- Investigation is still shaped for tokens: the smallest command that settles the question, with
  output trimmed. Due diligence never means dumping everything.
- Report evidence (exit codes, counts, versions, health-check output). Say plainly what wasn't verified.

## Quality guard (never traded for tokens)
- Every claim of "done" has evidence: counts, hashes, URLs or IDs, or a final visual check.
- Never guess to avoid a read. When unsure, read the smallest slice that settles the question.
- Destructive steps keep their full verification (e.g. three-way MD5 before deleting).
