# Claude usage guardrail — design and evidence

Written 2026-10-09 against Claude Code 2.1.295. Nothing changes until you run `install.sh`.

## 1. What the author's sessions showed

Sources: 254 transcripts (2026-08-18 to 09-10 and 10-07 to 10-09; the weeks between were not available).

| # | Pattern | Evidence |
|---|---|---|
| 1 | **Huge context on almost every turn. This is the main cost.** | 77% of main-session turns carried more than 200k tokens of context, and those turns account for 94% of all the context re-sent. Auto-compact only runs at ~967k, and your sessions reached 960k+. |
| 2 | **Sessions that run for days and switch projects.** | One session ran 6 days and 11,020 turns, re-sending 5.9 billion tokens. Another (Oct 7–9) mixed two web products, storage cleanup, transcription and SEO, with 2,666 turns and 1.34 billion tokens. |
| 3 | **Auto-continue spends each new 5-hour window as soon as it opens, often overnight.** | Six automatic "usage limit has reset, continue" resumes between Oct 7 and Oct 9. Then the weekly limit hit on Oct 9 (reset Oct 14). `autoContinueAtUsageLimit` is on by default. |
| 4 | **Subagents always run on the main model.** | 169 subagent spawns and none named a model, so they ran on the main session's model (Sonnet or Opus). The only exceptions were 52 turns on Haiku 4.5 by built-in helper agents. 42 were forks, which copy the entire conversation. Oct 7–8: 13 subagents ran on Opus 5.5. The 12 on Oct 8 were web-research jobs (3–16 page fetches each), which Haiku can do. |
| 5 | **Parallel bursts hit the 5-hour limit.** | Aug 26 14:58: 9 parallel Sonnet subagents and the main session hit the session limit in the same minute. Oct 8 02:25–03:01: six limit hits in 36 minutes. |
| 6 | **Several sessions at once.** | 14 pairs of main sessions overlapped in time (Oct 8). |
| 7 | **The limits are shared with claude.ai.** | Per Anthropic: the 5-hour and weekly limits are shared by claude.ai and Claude Code. Switching model does not free a session or weekly limit. Max also has a separate weekly limit for Fable (support.claude.com, "Using Claude Code with your Pro or Max plan"). |

Models used: Sonnet 5 (22,193 main turns, Aug–Sep), Opus 5.5 (4,189, Oct 7–9 only; your settings name no model, so the account
default applied), Haiku only in 52 subagent turns, **Fable never**. You hit limits on Sonnet in
August too (Aug 21: 4 limit messages, Aug 26: 13). **Switching models alone will not fix this.
Context size and the auto-resume behaviour matter more.**

One thing I can't measure: Anthropic does not publish how cached context re-reads are weighted
against output in plan limits. Its docs say only that long context "still draws usage for the whole
conversation". The direction is certain; the exact saving isn't.

## 2. The guardrail (4 layers)

**A. Settings** in `~/.claude/settings.json`. Only these keys are changed. The installer records any value they had before, and uninstall puts it back:

| Setting | Value | Why |
|---|---|---|
| `model` | `sonnet` (Sonnet 5.5) | Default for new sessions. Use `/model opus` when you want Opus. |
| `autoCompactWindow` | `300000` | Compact at 300k instead of ~967k (pattern 1). For a big task, launch with `claude --autocompact 1M`. |
| `autoContinueAtUsageLimit` | `false` | Stops the automatic resume at each reset (pattern 3). You can still resume from the limit menu. |
| `maxEffortLevel` | `high` | Blocks `xhigh` and `max` effort, which use far more thinking tokens. The default stays `medium`. |
| `env.CLAUDE_CODE_SUBAGENT_MODEL` | `sonnet` | Default for subagents that name no model and have no model of their own (general-purpose, the Vercel plugin agents). Built-in Explore and Plan ignore it, so the hook covers those. |
| `statusLine` | `statusline.py` | Shows `Sonnet 5.5 · ctx 142k · 5h 23% · week 41%` at all times. |

**B. Usage modes**, driven by the live 5-hour and weekly percentages that Claude Code gives the status line:

| Mode | When | Effect |
|---|---|---|
| normal | week < 60% and 5h < 80% | No extra cost or text. |
| conserve | week ≥ 60% or 5h ≥ 80% | Each prompt gets a short instruction: no forks, no parallel subagents, haiku/sonnet subagents only, stop at clean checkpoints. Opus/Fable sessions get a one-line suggestion to switch to `/model sonnet`. |
| web reserve | week ≥ 80% | **Claude Code refuses prompts**, keeping the last 20% of the week for claude.ai. Put `#override` anywhere in a prompt to go through anyway. |

**C. Hooks** (enforced by Claude Code, not by Claude's judgement):
- `agent_guard.py` (PreToolUse on Agent): built-in Explore with no model is sent to haiku, and Plan
  to sonnet. A subagent requested on Fable runs on Opus (Sonnet when conserving), and Opus becomes
  Sonnet when conserving. Forks are blocked when conserving. Forks always run on the main model.
  Agents that define their own model keep it.
  *Tested live: a Fable request ran on `claude-opus-5-5`, and Explore with no model ran on `claude-haiku-5-5`.*
- `model_gate.py` (PreModelSwitch): `/model fable` asks you to confirm and shows the context it will
  re-send. In conserve or reserve mode, `/model fable` is refused and `/model opus` asks first.
  Only a typed `/model …` can show that question. The Alt+P picker and `/config` treat it as
  "no", so use the typed command when you need a confirmed switch.
- `budget.py` (UserPromptSubmit): applies the modes in B. Prompts that start with `/` (such as
  `/model`, `/clear` or `/usage`) are never held back.
- If a script fails or its state file is unreadable, it stays silent and lets the prompt or switch through.

**D. Rules for Claude** (`~/.claude/CLAUDE.md`, about 30 lines): which model each kind of task
needs, based on your task types (Haiku for lookups, status and storage checks; Sonnet for builds,
UI, deploys, SEO and the audio pipeline; Opus for PRD→architecture, audits and the final 10/10
review; Fable only when you ask). Also: at most 3 subagents at once, keep tool output small,
suggest a fresh session when you change project, and never start new large work just because a
limit reset.

## 3. Decisions for you

1. **Default model**: Sonnet 5.5 *(recommended)*. Alternatives: keep Opus 5.5, or `opusplan`, which
   uses Opus in plan mode and Sonnet otherwise. You entered plan mode 8 times across 254
   sessions, so `opusplan` would run almost entirely on Sonnet.
2. **Thresholds**: conserve at 60% weekly or 80% 5-hour, web reserve at 80% weekly. Raise the
   reserve if you use claude.ai chat heavily.
3. **Compact window**: 300k *(recommended)*. 200k saves more but compacts more often during long builds.
4. **Fable**: confirm before switching *(recommended)*, or block it completely with
   `availableModels: ["sonnet","opus","haiku"]`.
5. **Effort cap** `high` and **auto-continue off**: keep both *(recommended)*.

## 4. Limits of this guardrail
- The usage percentages come from the status line, which only updates in interactive sessions after
  the first reply. `claude -p` runs and other machines don't update it. A reading whose reset time
  has passed counts as 0.
- **After switching accounts** (observed 2026-10-09): a session that ran `/login` mid-way kept
  reporting the old account's usage (98%) for hours, while the new account was at 2%. After any
  `/login`, start a new session and delete `~/.claude/guardrail/state.json`.
- The first prompt of a new session is still checked against the old account's numbers. Add `#override` once. The new account's first reply then replaces the old numbers,
  even when they are lower. To clear readings by hand, delete `~/.claude/guardrail/state.json`.
- Idle sessions keep re-sending their last numbers. Only a session whose numbers actually changed
  (after a real reply) updates the shared reading, so an idle window can't hide fresher numbers.
- Claude can't change the main session's model. It can only suggest `/model`.
- An agent whose own definition sets `model: opus` keeps Opus even when conserving. None of your
  enabled agents do this today.
- I could not confirm whether `/model opusplan` triggers the Fable/Opus confirmation.
- On a live-boot system everything in `~/.claude` disappears on reboot. Run `install.sh` again after a restore.
- Uninstall puts back your earlier `model` and `statusLine` values using `~/.claude/guardrail/prior.json`.
  If that file is lost (e.g. a reboot that kept `settings.json`), those two earlier values can't be
  recovered, and uninstall simply removes the guardrail's values. Today you have neither key set, so
  nothing would be lost.

## 5. Install / undo
- Install: `./install.sh`, then start a new session. It is safe to run twice.
- Undo: `./uninstall.sh` removes only what the guardrail added. Your earlier values
  come back. Anything you changed after installing (theme, a `/model` default, your own hooks) is kept.

## 6. How it was checked
- Scripts were tested in all three modes, across a window reset, and with missing, corrupt and
  non-numeric state files (all fail open and stay silent). With 40 sessions writing at once, every
  session was recorded and the file stayed valid. Prompts beginning with a slash command pass in
  reserve mode; prompts beginning with a file path such as `/home/...` are still held.
- Install and uninstall were tested on a scratch home folder: with no files, with your real
  `settings.json` and an existing `CLAUDE.md`, with invalid JSON (aborts, changes nothing), with
  changes made after install, twice in a row, and after a lost `prior.json`. `CLAUDE.md` came back
  byte for byte. `settings.json` came back with identical content (reformatted with 2-space indents).
- Two live headless runs confirmed the hooks change real subagents (results in section 2C).
- An independent review scored the first draft 6/10. All 15 findings were fixed, and round 2 scored
  8.5/10 with 4 new findings, also fixed above.
