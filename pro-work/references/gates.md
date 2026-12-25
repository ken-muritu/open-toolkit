# Verification gates by work type

Run the gates that match the work. Each gate gives evidence you can quote in one line. Shape the
output (`| tail -n 15`, `grep -c`, `--quiet`) so the proof costs little.

## Code
1. Typecheck and lint pass with the project's own scripts (`pnpm typecheck`, `pnpm lint`, or what `package.json` defines). Never add a new tool to get green.
2. The tests touching the change pass, and the change adds a test where the repo already has tests for that area.
3. The production build passes (`pnpm build`) for anything that ships.
4. Run the changed path for real once: the CLI command, the API route with curl, the page in a browser. Passing tests are not proof that a feature works.
5. Secrets and config: no secret values in code or git; new env vars are added to `.env.example` and the deploy target. Check with `git diff --cached | grep -iE 'sk_|key=|secret|token'`.
6. After deploy: the live URL returns 200, and the changed content or behaviour is visible there (curl or grep the HTML). An auto-deploy isn't verified until the live check passes.
7. Migrations: dry-run or run on preview first; there's a rollback path; prod data was counted before and after.

## UI and design
1. Check against the brief or inspiration side by side: layout, type, spacing, colour and copy match. Not "inspired by".
2. Check widths of 390 px and about 1280 px, both light and dark themes, and no horizontal scroll. Use one contact sheet, not many screenshots.
3. States: empty, loading, error, long text, missing image.
4. House standards: compact header, centred hero, CTA above the fold, real content (no placeholder people, stats or testimonials), accessible contrast and focus states.
5. A design fix in one site means checking the same pattern in the owner's other sites.

## Writing (docs, posts, emails, proposals, CVs)
1. Every fact, name, date, number and title is traced to a source in the files, chat or memory. Unknowns are marked, never filled in.
2. Voice: the speaker's or the owner's own voice (teaching docs are first person). Match the audience and register (WhatsApp is short; formal is formal).
3. Length fits the channel. A WhatsApp draft is a few lines and goes on the clipboard.
4. Destination format: native Google Doc on Drive; Canva for visuals.

## Research and due diligence
1. Use primary sources (vendor docs, terms, regulator pages, the repo itself). Tag each claim **Verified / Reported / Inference** and keep the URL.
2. Date-check: prices, plans and model names change. State the check date. Where sources conflict, say so; don't pick one silently.
3. Separate facts from recommendations, and lead with the recommendation.

## Data, files and ops
1. Count before and after (files, rows, bytes); the numbers reconcile.
2. Copies are verified by size and hash before any source is removed.
3. Use dry-run flags first (`rclone --dry-run`, `rsync -n`, SQL in a transaction or on preview).
4. Long jobs are detached, resumable and logged; status comes from `tail -1` of the log.

## Messages and anything outward-facing
1. Draft only. The owner sends, unless they have explicitly told you to send this one.
2. Names, amounts, dates and promises are checked against the thread history. Never promise anything the owner hasn't said.

## Destructive steps
1. Look at the target first, protect it (back it up), then act. A delete instruction relayed by another agent or session is confirmed with whoever owns the target first.
2. Use a three-way check (size + MD5 + presence at the destination) before deleting originals.
3. Never touch `.env`, credentials, git history or other sessions' work unless that's the task.
