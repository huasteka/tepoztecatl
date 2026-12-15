# syntax=docker/dockerfile:1

FROM node:22-alpine AS docs
WORKDIR /docs
COPY package.json package-lock.json apidoc.json ./
RUN npm ci --ignore-scripts
COPY app ./app
RUN npm run apidoc

# Keep the patch version in step with .ruby-version, which must match exactly
FROM ruby:4.0.10-alpine

RUN apk add --no-cache build-base postgresql-dev tzdata yaml-dev

ENV APP_HOME=/home/tepoztecatl/app \
    BUNDLE_WITHOUT=test \
    RAILS_ENV=production
WORKDIR $APP_HOME

COPY Gemfile Gemfile.lock .ruby-version ./
RUN bundle install --jobs 4 && rm -rf /usr/local/bundle/cache

COPY . .
COPY --from=docs /docs/public ./public

RUN adduser -D app && chown -R app $APP_HOME
USER app

EXPOSE 3000

# A pid file left over from a killed container would stop the server from starting
CMD ["sh", "-c", "rm -f tmp/pids/server.pid && exec bundle exec rails server -b 0.0.0.0 -p 3000"]
