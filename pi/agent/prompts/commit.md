---
description: Atomically commit changes split by purpose, then push
argument-hint: "[additional instructions]"
---
Review all unstaged and untracked changes via `git status` and `git diff`.

Group changes into atomic commits, each addressing exactly one purpose:

1. **One change per commit** — don't mix refactors with docs, don't mix feature work with cleanup.

2. **Conventional commits** without `chore`:
   - `feat` — new features
   - `fix` — bug fixes
   - `refactor` — code restructure (no behavior change)
   - `docs` — documentation, corpus, board, patrol logs
   - `style` — formatting only (eslint --fix, whitespace)
   - `test` — tests
   - `perf` — performance optimizations
   - `build` — build tooling, deps, CI
   - `ci` — CI configuration
   - No `chore` — it's an anti-pattern that encourages dumping unrelated changes.

3. **Scope the type** — `docs(corpus)`, `docs(board)`, `refactor(dashboard)`, `refactor(pnpm)`.

4. **Commit body** — 2-4 bullet points explaining what and why.

5. **Push** after all commits are created.

Before committing, present the commit plan to me for confirmation.

$@
