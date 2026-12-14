class ApplicationController < ActionController::API
  include Paginatable
  include ExceptionHandler

  def routing_error
    render_error(:not_found, "Not Found")
  end
end
