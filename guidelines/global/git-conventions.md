# Git Conventions

**Never** skip hooks with `--no-verify`.

## Commit Messages

Conventional commits:
- `feat:` new feature · `fix:` bug fix · `docs:` documentation · `style:` formatting
- `refactor:` refactoring · `test:` tests · `chore:` maintenance · `perf:` performance

Add a scope when relevant: `feat(back): add item search`, `fix(front): keep form values on error`,
`chore(infra): bump provider`.

## Branches

- `main` → production, `stage` → stage (deployed by CD).
- Work branches: `feature/<description>`, `fix/<description>`, `refactor/<description>`,
  `docs/<description>`.

## Before Opening a PR

- Run the affected suites locally (lint, typecheck, tests).
- `git fetch origin` and check the branch still merges cleanly into its base
  (`git merge-tree --write-tree origin/<base> HEAD`). On conflicts, merge the base, resolve,
  rerun the tests, then push.

## Code Review

- Keep PRs focused and reasonably sized.
- Describe what changed and why; reference the related issue.
- CI must be green before requesting review.
- Migrations get extra scrutiny: they cannot be edited after merge (see
  `migrations/immutable-migrations.md`).
