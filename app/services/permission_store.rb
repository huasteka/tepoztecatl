# Reads what zacatzontli stores in Redis about a signed-in user
class PermissionStore
  # The user's permissions, or nil when the user has no session
  def permissions_for(user_id)
    session = read("auth::#{user_id}")
    session && JSON.parse(session).fetch("permissions", [])
  end

  private

  def read(key)
    redis = Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379"))
    redis.get(key)
  ensure
    redis&.close
  end
end
