require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Same default as Zacatzontli (zacatzontli/jwt.js), so local tokens verify across services
  config.x.jwt_secret ||= "89c6d2bb0ca4c2e41d990ba4650409fe881c797b172db8712e5a3b8a0f3413ce3a1ce790f98e0aa88b8e4583db6e12803f3a2b77908fb4a8e28c3e3316b125f0"

  config.enable_reloading = true
  config.eager_load = false
  config.consider_all_requests_local = true
  config.server_timing = true

  # Toggle caching with `bin/rails dev:cache`
  if Rails.root.join("tmp/caching-dev.txt").exist?
    config.public_file_server.headers = { "cache-control" => "public, max-age=#{2.days.to_i}" }
  else
    config.action_controller.perform_caching = false
  end
  config.cache_store = :memory_store

  config.active_support.deprecation = :log
  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true
  config.active_record.query_log_tags_enabled = true
  config.action_controller.raise_on_missing_callback_actions = true
end
