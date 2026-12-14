---
name: new-endpoint
description: Use when adding or changing an API endpoint or resource in tepoztecatl (route, controller, serializer, apiDoc, locales, specs).
---

# Adding or changing an API endpoint

Reference implementation: `app/controllers/measure_units_controller.rb` + `app/serializers/measure_unit_serializer.rb` + `spec/requests/measure_units_spec.rb`. Mirror their style.

Work through each step that applies:

1. **Migration** – `bundle exec rails g migration ...` (or hand-write in `db/migrate/`). Never edit an existing one. `db/schema.rb` is gitignored, so the migrations are the schema; run `bundle exec rails db:migrate` and `RAILS_ENV=test bundle exec rails db:migrate`. Back uniqueness and presence validations with a unique index and `null: false`.
2. **Model** (`app/models/`) – associations + `validates`. `belongs_to` is already required. Associations that must block a delete use `dependent: :restrict_with_error`. Operations spanning several records go in a service (`app/services/`, see `StockTransfer`); stock quantities only change through `StockMovement`.
3. **Route** – inside `scope :api` in `config/routes.rb`, and **above** the catch-all `match "*path"` line.
4. **Controller** – inherit `SecuredApplicationController` (JWT auth). Conventions:
   - Persist with bang methods (`create!`, `update!`, `destroy!`, `find`) and let `ExceptionHandler` turn `RecordNotFound` → 404 and `RecordInvalid` / `RecordNotDestroyed` → 422. Don't rescue manually.
   - `index`: `render_page Model.order(...)`, preloading any association the serializer reads.
   - `create` → 201 with the record; `update`/`destroy` → `head :no_content`.
   - Strong params: `params.expect(key: [...])` for a nested payload, `params.permit(...)` for a flat one (so partial updates work).
5. **Serializer** (`app/serializers/`) – inherit `ApplicationSerializer`; JSON:API adapter (output is `data.attributes`). Pass `serializer:` / `each_serializer:` explicitly when a non-default one is needed.
6. **apiDoc** – add a `=begin ... =end` block above every action (`@api`, `@apiVersion 1.0.0`, `@apiGroup`, `@apiName`, `@apiHeader {String} Authorization ...`). Reuse `@apiUse QueryPagination`, `ResponseLinks`, `ResponsePagination`, `ErrorHandler`; add an `@apiDefine <Name>RequestBody` above the params method and an `@apiDefine <Name>Model` in the serializer. Check with `npm run apidoc`.
7. **Locales** – add the model's attributes under `activerecord.attributes.<model_name>` in **both** `config/locales/pt.yml` (default locale) and `config/locales/en.yml`. `ValidationErrorSerializer` uses them for 422 titles.
8. **Factory** – `spec/factories/<plural>.rb` using Faker.
9. **Model spec** – `spec/models/<model>_spec.rb` with shoulda-matchers (`validate_presence_of`, `belong_to`, ...). For `validate_uniqueness_of`, give it a valid `subject` with letters in the unique value.
10. **Request spec** – `spec/requests/<plural>_spec.rb`: `let(:user_id) { Faker::Number.digit }`, `let(:headers) { valid_headers }`, assert on `json['data']...`; cover 200/201/204 plus 404, 422 and a 401 with `invalid_headers`.

Finish by running the tests with the `run-tests` skill, then `bundle exec rubocop`.
