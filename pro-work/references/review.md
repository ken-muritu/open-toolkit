# Self-review: one pass before reporting

Read your own diff or output once, as a reviewer who wants to reject it. Answer each line; anything
that isn't a clear "yes" gets fixed, or named in the report.

## Brief
- Does it do exactly what was asked, all of it, and nothing extra?
- Are the done-criteria from gate 0 met, with evidence?
- Is every assumption verified, asked about, or stated?

## Correctness (bugs)
- Edge inputs: empty, null, huge, unicode/Swahili, duplicate, concurrent, offline, slow network.
- Errors are handled where they can happen, and nothing is swallowed silently.
- Off-by-one, timezone (EAT vs UTC), currency (KES vs USD), units, rounding.
- Async: awaited, no race conditions, and retries are idempotent (payments and webhooks especially).
- Security: input validated at the boundary, auth checked on the server, no secrets in client code or logs, webhook signatures verified.

## Gaps
- Anything half-done: a missing route, an unhandled state, a missing env var in deploy, no migration, docs not updated where the repo keeps docs.
- Anything the change breaks elsewhere (`grep -rn` for other callers of what you changed).

## Mismatches
- Code: naming, file layout, error style, component library, design tokens. Does it match the neighbours?
- Facts: the numbers, names and dates in the output agree with the source and with each other everywhere (title vs body, table vs text, mobile vs desktop copy).
- Design: matches the inspiration or brief and the site's existing system. One accent, one type scale.

## Slop
- Run the checklist in anti-slop.md. Generic phrasing, filler, invented examples or stock layouts get rewritten from the real material.
