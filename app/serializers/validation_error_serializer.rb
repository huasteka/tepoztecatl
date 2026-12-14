=begin
  @apiDefine ErrorHandler
  @apiError {Object} errors
  @apiError {Number} errors.status
  @apiError {String} errors.title
  @apiError {String} errors.detail
=end
class ValidationErrorSerializer
  def initialize(record, detail)
    @record = record
    @detail = detail
  end

  def serialize(status)
    code = Rack::Utils.status_code(status)
    { errors: @record.errors.map { |error| { status: code, title: error.full_message, detail: @detail } } }
  end
end
