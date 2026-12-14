# Reads the user id from the token in the Authorization header
class AuthorizeApiRequest
  def initialize(headers = {})
    @headers = headers
  end

  def call
    JsonWebToken.decode(token)[:user_id]
  end

  private

  attr_reader :headers

  # The token is the last word, with or without a scheme such as "Bearer"
  def token
    headers["Authorization"].to_s.split.last or
      raise(ExceptionHandler::MissingToken, ExceptionMessage.missing_token)
  end
end
