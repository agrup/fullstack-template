# Agent Implementation Workflow

When asked for a **new feature** or a **bug fix**, follow this workflow.

## 1. Analyze

- Clarify requirements and acceptance criteria if needed.
- Identify affected areas: `back/`, `front/`, `infra/`, migrations, tests.
- Note risks, dependencies, and edge cases.

## 2. Write an Implementation Plan

Create a **single Markdown file** in `plans/`:

- **Language**: English.
- **Filename**: dated and descriptive, e.g. `plans/YYYY-MM-DD_items-search.md`.
- **Content**: concise bullets, not prose. Name modules, files, key functions and data flow.
- **Structure** (adapt as needed):
  - Goal / problem statement
  - Approach
  - Backend changes (routes, use cases, domain, infrastructure, migrations)
  - Frontend changes (components, hooks, API usage)
  - Infra/config if relevant
  - Tests to add or update
  - Rollout steps if any

## 3. Implement

- Follow the plan, test-first (see `tdd-workflow.md`).
- If implementation shows a decision was wrong, update the plan file, then continue.
- Keep commits aligned with the plan (one logical step per commit when practical).

## 4. Verify Before Calling It Done

- Run the checks for each area you touched and read the output: `make check-back` /
  `make test-back`, `make check-front` / `make test-front`, `make check-infra` +
  `terraform validate`. An API change also means `make api-types`.
- For UI changes, exercise the flow in the running app, not only in tests.

Do **not** start coding a non-trivial change without the plan.
