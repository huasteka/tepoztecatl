# See https://puma.io/puma/Puma/DSL.html for the configuration DSL.

# Keep the thread count in line with the Active Record pool in config/database.yml.
threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads threads_count, threads_count

# `rails server` passes its own port (PORT, or 3000); this applies to a bare `puma`.
port ENV.fetch("PORT", 9702)

# Allow puma to be restarted by `bin/rails restart` command.
plugin :tmp_restart

pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
