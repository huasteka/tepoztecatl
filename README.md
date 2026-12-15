# Tepoztecatl

[![CircleCI](https://dl.circleci.com/status-badge/img/gh/huasteka/tepoztecatl/tree/main.svg?style=svg)](https://dl.circleci.com/status-badge/redirect/gh/huasteka/tepoztecatl/tree/main)
[![codecov](https://codecov.io/gh/huasteka/tepoztecatl/branch/main/graph/badge.svg)](https://codecov.io/gh/huasteka/tepoztecatl)

Tepoztecatl is a simple open source API for optimal inventory control, developed with [Ruby on Rails](http://rubyonrails.org).

## Setup

- [PostgreSQL](http://www.postgresql.org) 19
- [Ruby](https://www.ruby-lang.org/en) 4.0.10 (the exact version is in `.ruby-version`)
- [Node.js](https://nodejs.org), only to build the API documentation

After installing **Ruby**, open a terminal and run this command to install [Bundler](http://bundler.io/):

```sh
gem install bundler
```

## Installation

To download and build the project, open a terminal and execute:

```sh
git clone https://github.com/huasteka/tepoztecatl.git
cd tepoztecatl
bundle install
```

To serve the project run `bundle exec rails s`; the application will be served at `http://localhost:3000`.

## Configuration

The development and production databases are configured with environment variables:
`DATABASE_HOST`, `DATABASE_NAME`, `DATABASE_USERNAME` and `DATABASE_PASSWORD`.

`JWT_SECRET_KEY` must match the secret of the service that issues the tokens. It has a
default in development and test, and is required in production, together with `SECRET_KEY_BASE`.

To create the database and run the migrations:

```sh
bundle exec rake db:create db:migrate
```

Every endpoint also needs a permission, such as `storage.item.read`, which zacatzontli writes to Redis under
`auth::<user_id>`. Set `REDIS_URL` (default `redis://localhost:6379`). No entry is a 401, a missing permission a 403.

## Tests

```sh
bundle exec rspec
bundle exec rubocop
bundle exec brakeman
```

## Run

```sh
bundle exec rails s
```

## License

Tepoztecatl is Copyright © 2017 Huasteka.

It is free software, and may be redistributed under the terms specified in the [LICENSE.md](LICENSE.md)
