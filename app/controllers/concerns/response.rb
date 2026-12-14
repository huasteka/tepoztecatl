module Response

=begin
  @apiDefine QueryPagination
  @apiQuery {Number} [current_page]
  @apiQuery {Number} [page_size]
=end
  class Pagination
    DEFAULT_CURRENT_PAGE = 1
    DEFAULT_PAGE_SIZE = 10
    PAGE_RANGE = 1..1_000_000_000 # keeps the SQL offset within a bigint
    PAGE_SIZE_RANGE = 1..100

    attr_reader :current_page, :page_size

    def initialize(params)
      @current_page = bounded_integer(params['current_page'], DEFAULT_CURRENT_PAGE, PAGE_RANGE)
      @page_size = bounded_integer(params['page_size'], DEFAULT_PAGE_SIZE, PAGE_SIZE_RANGE)
    end

    def to_param
      { :page => @current_page, :per_page => @page_size }
    end

    private

    def bounded_integer(value, default, range)
      (Integer(value.to_s, 10, exception: false) || default).clamp(range)
    end
  end

=begin
  @apiDefine ResponsePagination
  @apiSuccess {Object} meta
  @apiSuccess {Object} meta.pagination
  @apiSuccess {Number} meta.pagination.current_page
  @apiSuccess {Number} meta.pagination.total_pages
  @apiSuccess {Number} meta.pagination.total_items
=end
  def pagination_meta(object)
    {
        current_page: object.current_page,
        total_pages: object.total_pages,
        total_items: object.total_entries
    }
  end
end