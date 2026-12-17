# Offer Military Aid

## What this project is

A Crusader Kings III (CK3) mod. It adds one character interaction: the player pays gold to give a ruler at war an army of hired troops. The army disbands when that war ends. The player picks the reward: opinion of the player (always accepted, scaled by the gold paid) or a favor hook on the recipient (the recipient must accept). The vanilla script facts the mod depends on are in [docs/info/ck3_script_findings.md](docs/info/ck3_script_findings.md).

The mod is for CK3 players on the current patch (1.21.x). "Done well" means it loads with no entries in `error.log`, overrides no vanilla file, and runs beside other mods without conflict.

## Principles

- Compatibility first. Add new files with the `oma_` prefix on every key; never override a vanilla file unless the user accepts the conflict cost for that change.
- Use vanilla mechanics where they exist (scaled gold values, `spawn_army` war binding, men-at-arms types, stress effects) instead of custom systems.
- Verify against the vanilla script, not memory. CK3 script changes between patches; a trigger or effect name is confirmed in the vanilla files before use.

## Project facts

- The shipped mod is the `src/` folder. Everything outside it (`docs/`, `.claude/`, `.devcontainer/`) is development only.
- The vanilla game folder is mounted read-only at `/ck3/game` in the dev container. Each developer sets its host path in `.devcontainer/.env` (template: `.devcontainer/.env.example`). Paradox files are never committed.
- Localization files are UTF-8 with a BOM; without the BOM the game ignores them. Every in-game string follows [docs/info/localization_style.md](docs/info/localization_style.md).
- Validation: lint with `ck3-tiger` against `/ck3/game`, then test in game with `-debug_mode` and read `error.log`. There is no automated test suite.

## Working method

Bias to caution over speed; when in doubt these beat momentum.

1. **Think before coding.** State assumptions. Surface multiple interpretations instead of silently picking one; if it's unclear, ask — don't infer and commit. Name a simpler approach before building the complex one.
2. **Simplicity first.** Minimum code that solves the stated problem. No speculative features, single-use abstractions, unrequested config, or guards for impossible cases. If the diff is 200 lines and the problem needed 50, rewrite it.
3. **Surgical changes.** Touch only what the task requires. Don't reformat or refactor adjacent code; match existing style. Remove orphans your edit creates; flag *pre-existing* dead code, don't silently delete it.
4. **Goal-driven.** Turn fuzzy asks into verifiable outcomes first: "add validation" → tests for invalid inputs; "fix the bug" → a failing repro that goes green. State a brief step → verify plan for multi-step work.
5. **Errors are yours.** Build / typecheck / lint / test failures surfaced during your work are yours to fix or escalate. "Pre-existing" and "unrelated" are deferrals, not diagnoses: if a failure truly predates your diff, say so concretely and ask — don't wave it away.
6. **Commits are explicit-only.** Never `git commit` / `push` unless asked *this turn*; "implement / fix / finish X" means do the work and leave it in the tree for review. Approval for one commit doesn't carry to the next. Before staging, sweep each touched file (not just the diff) for comments that fail the §Documentation & comments bar. When authorised: Conventional Commits (`feat` / `fix` / `docs` / `refactor` / `chore` / `test`, optional scope); a subject naming the change, and a *why*-focused body only where the diff doesn't show the reason. Write the body as Markdown bullets (`- `), one fact per bullet — never prose paragraphs. Each bullet is one physical line (never hard-wrap — it breaks the Markdown render), ≤400 chars.

## Documentation & comments

Decided things only. Explain **why, never what** — the reader can read the code. Never cite a tracking ID or origin tag (ticket / run / finding / PR, `#1234`, run-dates): they rot; describe the failure mode or constraint directly.

Keep CLAUDE.md slim (purpose + rules; update only when the project's purpose or feel changes). Reference docs hold decided things — open questions go in the plan for the work, not in reference docs; update the doc in the same change that alters what it describes. No work-tracking checklists in markdown; a plan lists steps, never their status.

**Layout.** `docs/info/` holds reference docs: the codebase, the architecture, and other decided things. `docs/plans/` holds implementation plans, written before the work starts. Delete a plan when its work is complete; a plan never carries a status.

**Comments** — default none; the bar to add one is high (deleting needs no reason, adding does). First fix the name or split the function — a comment is the last resort, not the first. A line is earned *only* by a *why* the code can't show: a load-bearing invariant, a rejected alternative, a security / concurrency rationale, a non-obvious encoding, a bug's failure mode. Everything else is noise, cut on sight — restating the next line, narrating a branch or how the code got here, re-describing a visible mechanism, hedging, scene-setting, field-restating JSDoc, section banners, per-function / per-block reflexes, commented-out code, names, dates, emojis. One line; a file-top docblock may carry a longer *why* (the module's role, load-bearing invariants), kept tight. Delete any duplicate the docblock or a neighbour already states; when unsure, delete. Bad: `// loop the array`. Good: none, or `// Retry: API flakes under load`.

**Prose docs** keep file:line refs and cross-doc pointers (relative links, anchored to stable headings). Drop tracking citations, run-dated / origin-tagged headings, "last updated", restated titles, and "revisit later". One idea per paragraph; a table for 3+ parallel facts; a heading with no body is a TODO. Filenames are `lower_snake_case` (subdir docs get descriptive names, not `README.md`); `UPPER_CASE` only for standard repo-root files (`CLAUDE.md`, `README.md`, `LICENSE`, `THIRD_PARTY_NOTICES.md`). Smell test per addition: finish "a future reader won't know that…" — can't? Delete it.
