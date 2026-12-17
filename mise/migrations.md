# Migrations (read when a change moves schema, data, an API, a config format or a dependency version)

Every stack does this differently (Alembic, Prisma, Flyway, EF, Rails, Ecto, plain SQL, codemods, version bumps). Use the project's own tool and convention, named in `docs/PROJECT_STACK.md`; if that line is empty, find it in the repo and fill it in. These points hold in any of them:

- Ask the user first (schema changes, new dependencies). State what changes, what it affects, and the rollback.
- Make it reversible, or say plainly that it is not. Never edit an already-applied migration; add a new one.
- Prefer steps that keep old and new code working together (add, backfill, switch, then remove) over one big switch, when live data or several deployed versions exist.
- Back up or snapshot before destructive data changes. Never run against production data yourself.
- Verify on a copy or fresh database: apply, check the result, roll back, apply again. Add the check to the plan's Verify.
- Dependency bumps: read the changelog for breaking changes, bump one thing at a time, run Test and Check after each.
