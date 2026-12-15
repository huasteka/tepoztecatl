source "https://rubygems.org"

ruby file: ".ruby-version"

gem "rails", "~> 8.1.0"
gem "pg", "~> 1.6"
gem "puma", ">= 6"
gem "active_model_serializers", "~> 0.10.15"
gem "will_paginate", "~> 4.0"
gem "jwt", "~> 3.0"
gem "rack-cors"
gem "redis", "~> 5.4"
gem "bootsnap", require: false
gem "tzinfo-data", platforms: %i[windows jruby]

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "rspec-rails", "~> 8.0"
  gem "factory_bot_rails"
  gem "faker", "~> 3.0"
  gem "rubocop-rails-omakase", require: false
  gem "brakeman", require: false
end

group :test do
  gem "shoulda-matchers"
  gem "simplecov", require: false
  gem "simplecov-cobertura", require: false
end
