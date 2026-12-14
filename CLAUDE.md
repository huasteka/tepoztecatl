# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Tepoztecatl is an API-only Rails 8.1 app (Ruby 4.0, PostgreSQL 17) for inventory control: storages, items, measure units, and stock operations (deposit / withdraw / transfer). It is a git submodule of the `ometeotl` orchestration repo (`../`), where `../docker-compose.yml` runs it as the `app-storage` service (host port 9702 → container 3000). Authentication tokens are issued by a separate service (Zacatzontli); this app only verifies them.

The exact Ruby version is in `.ruby-version`, and the `Gemfile` requires that exact patch. Change it together with the images in `Dockerfile` and `.circleci/config.yml`.

## Commands

```sh
bundle install
bundle exec rails db:create db:migrate
bundle exec rails s                       # Puma on port 3000 (PORT env overrides)
bundle exec rspec                         # full suite (SimpleCov coverage)
bundle exec rspec spec/requests/items_spec.rb        # single file
bundle exec rspec spec/requests/items_spec.rb:42     # single example by line
bundle exec rubocop                       # lint (rubocop-rails-omakase); -a autocorrects
bundle exec brakeman --no-pager           # security scan
npm install                               # also regenerates API docs (postinstall → apidoc)
npm run apidoc                            # build apiDoc HTML into ./public from controller/serializer comments
```

### Without a local Ruby (Docker)

```sh
docker network create tepoz-test
docker run -d --rm --name tepoz-pg --network tepoz-test \
  -e POSTGRES_USER=postgres -e POSTGRES_HOST_AUTH_METHOD=trust postgres:17-alpine
docker run --rm --network tepoz-test -v "$(pwd):/app" -w /app -v tepoz-bundle:/usr/local/bundle \
  -e RAILS_ENV=test -e DATABASE_HOST=tepoz-pg ruby:$(cat .ruby-version) \
  bash -c "bundle install && bundle exec rails db:create db:migrate && bundle exec rspec"
```

In Git Bash on Windows, prefix `docker run` with `MSYS_NO_PATHCONV=1` and use `$(pwd -W)`, or paths get rewritten.

## Configuration

- Dev/prod DB settings come from `DATABASE_HOST`, `DATABASE_NAME`, `DATABASE_USERNAME`, `DATABASE_PASSWORD`. The test DB is `tepoztecatl_test` as user `postgres` with no password, on `DATABASE_HOST` (default `localhost`).
- `JWT_SECRET_KEY` must equal the secret Zacatzontli signs with. Development and test default to Zacatzontli's default. Production refuses to boot without it, and also needs `SECRET_KEY_BASE`.
- `RAILS_LOG_LEVEL` (production, default `info`), `RAILS_SERVE_STATIC_FILES` (production: serve `public/`).
- `db/schema.rb` and `/public` are gitignored; the schema comes from running migrations, and `public/` is generated apiDoc output (`/` redirects to `/index.html`).
- A PostToolUse hook (`.claude/hooks/ruby-syntax-check.sh`) runs `ruby -c` on every edited `.rb` file.
- Project skills: `run-tests` (prepares the test DB, then runs rspec) and `new-endpoint` (checklist for adding a resource or endpoint).

## Architecture

**Routing** (`config/routes.rb`): everything lives under `/api`. CRUD `resources` for `storages`, `measure_units`, `items`; `POST /api/storages/:parent_id/add` creates a nested storage; stock operations live under `/api/operations/stocks/...` in `OperationsController`. A catch-all route sends unknown paths to `ApplicationController#routing_error` (JSON 404).

**Auth**: every resource controller inherits `SecuredApplicationController`, whose `before_action` runs `AuthorizeApiRequest` (`app/services/`). It takes the last word of the `Authorization` header and decodes it with `JsonWebToken` (`app/lib/`), HS256 only. Only `user_id` is read from the payload (`current_user_id`); there is no User model. A missing or invalid token becomes a 401.

**Services** (`app/services/`): anything that changes a stock quantity goes through these.
- `StockMovement` records one deposit or withdrawal under a row lock and calls `Stock#apply!`.
- `StockTransfer` runs a withdrawal and a deposit in one transaction, locking both stock rows in id order so opposite transfers cannot deadlock.

**Error handling** (`app/controllers/concerns/exception_handler.rb`): `rescue_from` maps `RecordNotFound` → 404, and `RecordInvalid` / `RecordNotDestroyed` → 422. Controllers therefore use bang methods (`create!`, `update!`, `destroy!`) and let exceptions propagate. 422 titles are the model's `full_message`, translated through `config/locales/en.yml` and `pt.yml` (default locale `:pt`). New attributes and `restrict_with_error` associations need entries under `activerecord.attributes.<model>`.

**Responses**: ActiveModelSerializers with the `:json_api` adapter (`config/initializers/active_models_serializer.rb`), served as `application/vnd.api+json` (`config/initializers/mime_types.rb`). Serializers inherit `ApplicationSerializer`, whose `summary` builds the nested `{ id, ... }` objects. Index actions call `render_page` (`Paginatable`): `current_page` / `page_size` query params (default size 10, at most 100), `meta.pagination` in the response.

The UI (`tezcatlipoca`) depends on the payload shapes; `spec/requests/payload_shapes_spec.rb` pins them.

**Domain model**:
- `Storage` is a self-referential tree (`parent_id`; children are destroyed with the parent). The index lists only root storages, with children included.
- `Item` has separate `input_measure_unit` and `output_measure_unit` (both `MeasureUnit`) plus their quantities.
- `Stock` is the (storage, item) row holding `quantity` (≥ 0) and an optional `minimum_quantity`. `Stock.for(storage_id, item_id)` finds or creates it.
- `Operation` (enum `deposit`/`withdraw`, quantity > 0) records each movement. A withdrawal that would go negative fails `Stock` validation and returns 422.
- `Transfer` links a withdraw operation and a deposit operation.
- Items, measure units and storages that are in use cannot be deleted (422). The database enforces uniqueness, required columns and `numeric(12, 2)` quantities.

**API docs**: endpoints are documented with apiDoc blocks inside `=begin`/`=end` comments in controllers and serializers (`@apiDefine` blocks are shared through `@apiUse`). When you add or change an endpoint, update its block.

## Tests

RSpec with FactoryBot, Faker and shoulda-matchers; each example runs in a transaction (the concurrency specs in `spec/services/` opt out and clean up after themselves). `spec/support/` is auto-required. Request specs (`spec/requests/`) authenticate with `valid_headers` from `ControllerSpecHelper`, which needs a `let(:user_id)` in scope, and parse bodies with `json` from `RequestSpecHelper`. Assertions follow the JSON:API shape, for example `json['data']['attributes']`. `count_queries` (`spec/support/query_counter.rb`) guards against N+1.
