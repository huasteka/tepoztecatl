source 'https://rubygems.org'

ruby '>= 2.7'

gem 'rails', '~> 6.1.0'
gem 'pg', '~> 1.5'
# Rails < 7.1 breaks on concurrent-ruby 1.3.5+; remove after the 7.1 hop
gem 'concurrent-ruby', '< 1.3.5'
gem 'puma', '>= 6'
gem 'active_model_serializers', '~> 0.10.15'
gem 'will_paginate', '~> 4.0'
gem 'jwt', '~> 3.0'
gem 'rack-cors'
gem 'bootsnap', require: false
gem 'tzinfo-data', platforms: %i[mingw mswin x64_mingw jruby]

group :development, :test do
  gem 'debug', platforms: %i[mri mingw x64_mingw]
  gem 'rspec-rails'
  gem 'factory_bot_rails'
  gem 'faker', '>= 3.0'
end

group :test do
  gem 'shoulda-matchers'
  gem 'simplecov', require: false
  gem 'simplecov_json_formatter', require: false
end
