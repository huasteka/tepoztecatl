class JsonWebToken
  # Zacatzontli (jsonwebtoken / passport-jwt) signs HS256
  ALGORITHM = 'HS256'.freeze

  def self.encode(payload, expires_at = 24.hours.from_now)
    JWT.encode(payload.merge(exp: expires_at.to_i), secret, ALGORITHM)
  end

  def self.decode(token)
    payload, _header = JWT.decode(token, secret, true, algorithm: ALGORITHM)
    payload.with_indifferent_access
  rescue JWT::DecodeError => e # parent of expired, bad signature and malformed
    raise ExceptionHandler::InvalidToken, e.message
  end

  def self.secret
    Rails.configuration.x.jwt_secret
  end
  private_class_method :secret
end
