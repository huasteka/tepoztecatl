=begin
  @apiDefine ResponseLinks
  @apiSuccess {Object} links
  @apiSuccess {String} links.self
  @apiSuccess {String} links.first
  @apiSuccess {String} links.prev
  @apiSuccess {String} links.next
  @apiSuccess {String} links.last
=end
class SecuredApplicationController < ApplicationController
  PERMITTED_OBJECTS = {
    "storages" => "storage", "items" => "item", "measure_units" => "measure_unit", "operations" => "stock"
  }.freeze
  PERMITTED_ACTIONS = {
    "index" => "read", "show" => "read", "history" => "read",
    "create" => "create", "create_child" => "create", "deposit" => "create", "withdraw" => "create", "transfer" => "create",
    "update" => "update", "set_minimum_stock" => "update",
    "destroy" => "delete"
  }.freeze

  # in this order, and ahead of the callbacks that load records
  before_action :authorize_request, :authorize_permission

  private

  attr_reader :current_user_id

  def authorize_request
    @current_user_id = AuthorizeApiRequest.new(request.headers).call
  end

  # an action missing from the tables raises, so it cannot be left open by accident
  def authorize_permission
    permissions = PermissionStore.new.permissions_for(current_user_id)
    return render_error(:unauthorized, "Unauthorized") if permissions.nil?

    required = "storage.#{PERMITTED_OBJECTS.fetch(controller_name)}.#{PERMITTED_ACTIONS.fetch(action_name)}"
    render_error(:forbidden, "Forbidden") unless permissions.include?(required)
  end
end
