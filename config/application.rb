require_relative "boot"

require "rails"
# Only the frameworks this API uses (ActiveModelSerializers needs Action View)
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Tepoztecatl
  class Application < Rails::Application
    config.load_defaults 8.1

    config.i18n.available_locales = [ :en, :pt ]
    config.i18n.default_locale = :pt

    config.api_only = true

    # Secret shared with Zacatzontli, which issues the tokens this API verifies
    config.x.jwt_secret = ENV["JWT_SECRET_KEY"].presence
  end
end
