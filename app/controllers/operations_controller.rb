class OperationsController < SecuredApplicationController
  before_action :set_stock, only: [:deposit, :withdraw]
  before_action :set_stock_by_id, only: [:set_minimum_stock]

=begin
  @api {post} /operations/stocks/deposit Deposit into stock
  @apiVersion 1.0.0
  @apiGroup Operations
  @apiName CreateStockDeposit
  @apiHeader {String} Authorization Generated JWT token
  @apiUse StockRequestBody
  @apiUse StockModel
  @apiUse ErrorHandler
=end
  def deposit
    move_stock(:deposit)
  end

=begin
  @api {post} /operations/stocks/withdraw Withdraw from stock
  @apiVersion 1.0.0
  @apiGroup Operations
  @apiName CreateStockWithdraw
  @apiHeader {String} Authorization Generated JWT token
  @apiUse StockRequestBody
  @apiUse StockModel
  @apiUse ErrorHandler
=end
  def withdraw
    move_stock(:withdraw)
  end

=begin
  @api {post} /operations/stocks/:stock_id/set_minimum Set item stock minimum
  @apiVersion 1.0.0
  @apiGroup Operations
  @apiName SetStockItemLimit
  @apiHeader {String} Authorization Generated JWT token
  @apiParam {Number} stock_id
  @apiBody {Number} minimum_quantity
  @apiUse ErrorHandler
=end
  def set_minimum_stock
    @stock.minimum_quantity = params.permit(:minimum_quantity)[:minimum_quantity]
    @stock.save!
    head :no_content
  end

=begin
  @api {post} /operations/stocks/transfer Transfer item from stock
  @apiVersion 1.0.0
  @apiGroup Operations
  @apiName CreateStockTransfer
  @apiHeader {String} Authorization Generated JWT token
  @apiBody {Object} transfer
  @apiBody {Number} transfer.from_storage_id
  @apiBody {Number} transfer.to_storage_id
  @apiBody {Number} transfer.item_id
  @apiBody {Number} transfer.quantity
  @apiUse ErrorHandler
=end
  def transfer
    transfer_params = params.expect(transfer: [ :from_storage_id, :to_storage_id, :item_id, :quantity ])
    StockTransfer.call(**transfer_params.to_h.symbolize_keys)
    head :no_content
  end

=begin
  @api {post} /operations/stocks/history Fetch the history of stock operations
  @apiVersion 1.0.0
  @apiGroup Operations
  @apiName FetchOperationHistory
  @apiHeader {String} Authorization Generated JWT token
  @apiQuery {Number} [storage_id]
  @apiUse QueryPagination
  @apiUse OperationModel
  @apiUse ResponseLinks
  @apiUse ResponsePagination
  @apiUse ErrorHandler
=end
  def history
    pagination = Pagination.new params
    operations = Operation.joins(stock: [:storage, :item]).preload(stock: [:storage, :item])
    operations = operations.where({stocks: {storage_id: params[:storage_id]}}) if params[:storage_id].present?
    operations = operations.paginate(pagination.to_param).order(created_at: :desc)
    render json: operations,
           meta: {pagination: pagination_meta(operations)},
           each_serializer: OperationSerializer,
           status: :ok
  end

  private

  def move_stock(type)
    StockMovement.call(stock: @stock, type: type, quantity: operation_params[:quantity])
    render json: @stock, status: :created
  end

=begin
  @apiDefine StockRequestBody
  @apiBody {Object} operation
  @apiBody {Number} operation.storage_id
  @apiBody {Number} operation.item_id
  @apiBody {Number} operation.quantity
=end
  def set_stock
    @stock = Stock.find_or_create_stock(operation_params[:storage_id], operation_params[:item_id])
  end

  def operation_params
    params.expect(operation: [ :storage_id, :item_id, :quantity ])
  end

  def set_stock_by_id
    @stock = Stock.find(params[:stock_id]);
  end

end
