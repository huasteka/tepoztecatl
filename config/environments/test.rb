Rails.application.configure do
  # Same default as Zacatzontli (zacatzontli/jwt.js), so local tokens verify across services
  config.x.jwt_secret ||= "89c6d2bb0ca4c2e41d990ba4650409fe881c797b172db8712e5a3b8a0f3413ce3a1ce790f98e0aa88b8e4583db6e12803f3a2b77908fb4a8e28c3e3316b125f0"

  config.enable_reloading = false
  config.eager_load = ENV["CI"].present?
  config.public_file_server.headers = { "cache-control" => "public, max-age=3600" }
  config.consider_all_requests_local = true
  config.cache_store = :null_store
  config.action_dispatch.show_exceptions = :rescuable
  config.action_controller.allow_forgery_protection = false
  config.active_support.deprecation = :stderr
  config.action_controller.raise_on_missing_callback_actions = true
end
