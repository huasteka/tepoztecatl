# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Tepoztecatl is an API-only Rails 6.0 app (Ruby 2.7.3, PostgreSQL) for inventory control: storages, items, measure units, and stock operations (deposit / withdraw / transfer). It is a git submodule of the `ometeotl` orchestration repo (`../`), where `../docker-compose.yml` runs it as the `app-storage` service (host port 9702 → container 3000). Authentication tokens are issued by a separate service (Zacatzontli); this app only verifies them.

## Commands

```sh
bundle install
bundle exec rake db:create db:migrate
bundle exec rails s                       # Puma, defaults to port 9702 (config/puma.rb; PORT env overrides)
bundle exec rspec                         # full suite (SimpleCov coverage)
bundle exec rspec spec/requests/items_spec.rb        # single file
bundle exec rspec spec/requests/items_spec.rb:42     # single example by line
npm install                               # also regenerates API docs (postinstall → apidoc)
npm run apidoc                            # build apiDoc HTML into ./public from controller/serializer comments
```

- Dev/prod DB settings come from env vars `DATABASE_HOST`, `DATABASE_NAME`, `DATABASE_USERNAME`, `DATABASE_PASSWORD`. The test DB is hardcoded: `tepoztecatl_test` on `localhost` as user `postgres` with no password (matches CircleCI).
- `db/schema.rb` and `/public` are gitignored; the schema comes from running migrations, and `public/` is generated apiDoc output (`/` redirects to `/index.html`).
- No linter is configured. A PostToolUse hook (`.claude/hooks/ruby-syntax-check.sh`) runs `ruby -c` on every edited `.rb` file.
- Project skills: `run-tests` (prepares the test DB, then runs rspec) and `new-endpoint` (checklist for adding a resource or endpoint).

## Architecture

**Routing** (`config/routes.rb`): everything lives under `/api`. CRUD `resources` for `storages`, `measure_units`, `items`; `POST /api/storages/:parent_id/add` creates a nested storage; stock operations are custom routes under `/api/operations/stocks/...` handled by `OperationsController`. A catch-all route sends unknown paths to `ApplicationController#routing_error` (JSON 404).

**Auth**: every resource controller inherits `SecuredApplicationController`, whose `before_action` runs `AuthorizeApiRequest` (`app/auth/`). It decodes a JWT from the `Authorization` header with `JsonWebToken` (`app/lib/`), HMAC-signed with `secret_key_base`. Only `user_id` is read from the payload; there is no User model. Requests with a missing or invalid token raise `ExceptionHandler::MissingToken` / `InvalidToken`, which become 401s.

**Error handling** (`app/controllers/concerns/exception_handler.rb`): `rescue_from` maps `RecordNotFound` → 404 and `RecordInvalid` → 422. Controllers therefore use bang methods (`create!`, `save!`) and let exceptions propagate. 422 bodies are built by `ValidationErrorSerializer`, which resolves messages through I18n (`config/locales/en.yml`, `pt.yml`; default locale is `:pt`). New model attributes need locale entries under `activerecord.attributes.<model>`.

**Responses**: ActiveModelSerializers with the `:json_api` adapter (`config/initializers/active_models_serializer.rb`), so payloads look like `{ data: { id, type, attributes, relationships } }`. Index actions paginate with `will_paginate` through `Response::Pagination` (`current_page` / `page_size` query params, default page size 10) and return `meta.pagination`. Endpoints pick their serializers explicitly: `SimpleItemSerializer` for the list, `ItemWithStocksSerializer` for show.

**Domain model**:
- `Storage` is a self-referential tree (`parent_id`, `children` autosaved and destroyed with the parent). The index lists only root storages, with children included.
- `Item` has separate `input_measure_unit` and `output_measure_unit` (both `MeasureUnit`) plus their quantities. The controller resolves `*_measure_unit_id` params into associations.
- `Stock` is the (storage, item) join row holding `quantity` (must be ≥ 0) and an optional `minimum_quantity`. It is created lazily with `Stock.find_or_create_stock`.
- `Operation` (enum `deposit`/`withdraw`) records each movement against a stock. Stock quantity is updated in the controller/service, not in model callbacks, so a withdraw that would go negative fails `Stock` validation and returns a 422.
- `Transfer` links a withdraw operation and a deposit operation. `TransferService#handle_transfer` (a controller concern) runs both inside one DB transaction.

**API docs**: endpoints are documented with apiDoc blocks inside `=begin`/`=end` comments in controllers and serializers (`@apiDefine` blocks are shared through `@apiUse`). When you add or change an endpoint, update its block.

## Tests

RSpec with FactoryBot, Faker, shoulda-matchers, and DatabaseCleaner. `spec/support/` is auto-required. Request specs (`spec/requests/`) authenticate with `valid_headers` from `ControllerSpecHelper`, which needs a `let(:user_id)` in scope, and parse bodies with `json` from `RequestSpecHelper`. Assertions follow the JSON:API shape, for example `json['data']['attributes']`.
