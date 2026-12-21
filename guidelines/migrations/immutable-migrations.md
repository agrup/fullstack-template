# Migration Rules (Alembic)

All schema changes are Alembic revisions in `back/src/alembic/versions/`.

## 1. Merged Revisions Are Immutable

**Never edit a revision that has been merged** (it may already have run in stage or production).

- To fix or extend the schema, create a **new** revision.
- You may edit a revision freely while it only exists on your branch and has not been applied
  to any shared database.

**Example:**
- ❌ Editing `0002_create_items.py` to add a column.
- ✅ Adding `0003_add_items_archived_at.py` with `op.add_column(...)`.

## 2. Writing a Revision

- `cd back && uv run alembic revision --autogenerate -m "add items archived_at"`, then **read and
  fix** the generated file. Autogenerate does not see check constraints, server defaults
  reliably, renames (they become drop + add), triggers, functions or data changes.
- Descriptive English message; keep the numbering/naming scheme the repo uses.
- One logical change per revision. Schema and data backfills may share a revision only when
  small; large backfills get their own.
- Always implement `downgrade()` when it is possible; if not, raise with an explanation.
- New ORM models must be imported in `back/src/models.py` or autogenerate won't see them.
- No imports of application ORM models inside revisions (they change over time); use
  `op` / `sa.table()` snapshots instead.

## 3. Safe Changes on a Live Database

- Add columns as nullable or with a server default; backfill; then tighten (`NOT NULL`) in a
  later revision.
- Dropping or renaming a column the running code still reads takes two deploys: stop using it,
  then drop it.
- Create large indexes `CONCURRENTLY` (inside `op.get_context().autocommit_block()`).

## 4. Verify

- `alembic upgrade head` then `alembic downgrade -1` then `upgrade head` again on the local DB.
- Run the integration suite (it rebuilds the schema in `app_test` from the models; the migration itself is checked by the up/down/up above and `alembic check`).
- CD runs `alembic upgrade head` as the `myapp-migrate-<env>` Cloud Run Job **before** deploying
  the service, so new code must tolerate the previous schema for a moment and vice versa.
