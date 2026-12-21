# Language

## Repository artifacts: English

- **Code**: identifiers, comments, docstrings, log messages.
- **Database objects**: table, column, index, constraint names and migration filenames.
- **Documentation**: READMEs, `guidelines/`, `plans/`, ADRs.
- **Commit messages and PR descriptions** (conventional commits, see `git-conventions.md`).

## User-facing copy

UI labels and end-user error messages follow the product's localization needs. Keep them in one
place (e.g. a messages module or i18n files) rather than scattered string literals.

## Chat / assistant output

The language used in chat with AI assistants is up to the team. Anything that ends up committed
(code, docs, commit messages) still follows the English rule above.
