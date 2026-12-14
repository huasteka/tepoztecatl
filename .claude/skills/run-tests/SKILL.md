---
name: run-tests
description: Run the tepoztecatl RSpec suite, a single spec file, or a single example (path:line). Prepares the test database first.
---

# Running the tests

Argument (optional): a spec path, or `path:line` for one example. No argument = whole suite.

1. **Check Postgres.** The test DB is set in `config/database.yml`: `tepoztecatl_test` on `$DATABASE_HOST` (default `localhost`) port 5432, user `postgres`, no password. Check reachability, e.g. `pg_isready -h localhost -p 5432` (or try step 2 and read the error).
   - If it's down, tell the user. Options: a local Postgres, the Docker commands in `CLAUDE.md` (no local Ruby needed), or `docker compose up -d postgres-db` from the parent `ometeotl` repo (`../docker-compose.yml`). Note that container uses user `root`/`root`, so a `postgres` role with no password must exist there for the test config to work. Do not edit `config/database.yml` to work around this without asking.
2. **Prepare the schema** (idempotent):
   ```sh
   RAILS_ENV=test bundle exec rails db:create db:migrate
   ```
3. **Run specs:**
   ```sh
   bundle exec rspec                 # whole suite
   bundle exec rspec <path>          # one file
   bundle exec rspec <path>:<line>   # one example
   ```
4. **Report** the summary line and each failure (spec name, expected vs got, file:line). SimpleCov writes coverage to `coverage/` (gitignored); mention the percentage only if asked.
