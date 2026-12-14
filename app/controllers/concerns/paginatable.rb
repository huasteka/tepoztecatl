# Renders one page of a collection, with its position in meta.pagination
module Paginatable
  extend ActiveSupport::Concern

  DEFAULT_PAGE_SIZE = 10
  PAGE_SIZE_RANGE = 1..100
  PAGE_RANGE = 1..1_000_000_000 # keeps the SQL offset within a bigint

  private

=begin
  @apiDefine QueryPagination
  @apiQuery {Number} [current_page=1]
  @apiQuery {Number{1-100}} [page_size=10]
=end
  def render_page(scope, **render_options)
    page = scope.paginate(page: current_page, per_page: page_size)
    render json: page, meta: { pagination: pagination_meta(page) }, **render_options
  end

  def current_page
    bounded_integer(params[:current_page], default: PAGE_RANGE.begin, range: PAGE_RANGE)
  end

  def page_size
    bounded_integer(params[:page_size], default: DEFAULT_PAGE_SIZE, range: PAGE_SIZE_RANGE)
  end

  def bounded_integer(value, default:, range:)
    (Integer(value.to_s, 10, exception: false) || default).clamp(range)
  end

=begin
  @apiDefine ResponsePagination
  @apiSuccess {Object} meta
  @apiSuccess {Object} meta.pagination
  @apiSuccess {Number} meta.pagination.current_page
  @apiSuccess {Number} meta.pagination.total_pages
  @apiSuccess {Number} meta.pagination.total_items
=end
  def pagination_meta(page)
    {
      current_page: page.current_page,
      total_pages: page.total_pages,
      total_items: page.total_entries
    }
  end
end
