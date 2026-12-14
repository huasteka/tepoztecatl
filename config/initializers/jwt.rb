# Fail at boot rather than rejecting every request with a missing secret
if Rails.env.production? && Rails.configuration.x.jwt_secret.blank?
  raise "JWT_SECRET_KEY must be set in production"
end
