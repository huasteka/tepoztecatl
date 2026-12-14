# Turns the exceptions the API raises on purpose into JSON error responses
module ExceptionHandler
  extend ActiveSupport::Concern

  class AuthenticationError < StandardError; end
  class MissingToken < StandardError; end
  class InvalidToken < StandardError; end

  included do
    rescue_from AuthenticationError, MissingToken, InvalidToken, with: :render_unauthorized
    rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
    rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
    rescue_from ActiveRecord::RecordNotDestroyed, with: :render_record_not_destroyed
  end

  private

  def render_unauthorized(exception)
    render_error(:unauthorized, exception.message)
  end

  def render_not_found(exception)
    render_error(:not_found, exception.message)
  end

  def render_unprocessable_entity(exception)
    render_validation_errors(exception.record, exception.message)
  end

  def render_record_not_destroyed(exception)
    render_validation_errors(exception.record, exception.message)
  end

  def render_validation_errors(record, detail)
    status = :unprocessable_content
    render json: ValidationErrorSerializer.new(record, detail).serialize(status), status: status
  end

  def render_error(status, title)
    render json: { errors: [ { status: Rack::Utils.status_code(status), title: title } ] }, status: status
  end
end
