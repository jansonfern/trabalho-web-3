class OrdersController < ApplicationController
  include Authenticable
  before_action :set_order, only: [:show, :update, :destroy, :approve, :reject, :complete]

  def index
    @orders = policy_scope(Order).includes(:user, order_items: :product)
    render json: @orders.as_json(include: [:user, order_items: { include: :product }]), status: :ok
  end

  def show
    authorize @order
    render json: @order.as_json(include: [:user, order_items: { include: :product }]), status: :ok
  end

  def create
    @order = Order.new(order_params)
    @order.user = current_user
    @order.status = 'pending'
    @order.total_amount = 0
    authorize @order

    if @order.save
      # Criar order_items se fornecidos
      if order_items_params.present?
        ActiveRecord::Base.transaction do
          order_items_params.each do |item_params|
            product = Product.find(item_params[:product_id])
            quantity = item_params[:quantity].to_i

            # Validar estoque
            unless product.in_stock? && product.stock_quantity >= quantity
              raise ActiveRecord::RecordInvalid.new(@order.tap { |o| o.errors.add(:base, "Produto #{product.name} sem estoque suficiente") })
            end

            @order.order_items.create!(
              product: product,
              quantity: quantity,
              price: product.price
            )

            # Reduzir estoque
            product.reduce_stock(quantity)
          end
          @order.update_total!
        end
      end

      # Enviar email de confirmação de pedido
      OrderMailer.order_created(@order).deliver_now

      render json: @order.as_json(include: [:user, order_items: { include: :product }]), status: :created
    else
      render json: {
        error: 'Erro ao criar pedido',
        details: @order.errors.full_messages
      }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: 'Produto não encontrado' }, status: :not_found
  rescue ActiveRecord::RecordInvalid => e
    render json: {
      error: 'Erro ao criar pedido',
      details: @order.errors.full_messages
    }, status: :unprocessable_entity
  end

  def update
    authorize @order
    if @order.update(order_params)
      @order.update_total! if order_items_params.present?
      render json: @order.as_json(include: [:user, order_items: { include: :product }]), status: :ok
    else
      render json: {
        error: 'Erro ao atualizar pedido',
        details: @order.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @order
    @order.destroy
    render json: { message: 'Pedido deletado com sucesso' }, status: :ok
  end

  def approve
    authorize @order, :approve?
    if @order.update(status: 'approved')
      # Enviar email de atualização de status
      OrderMailer.order_status_changed(@order).deliver_now
      render json: @order, status: :ok
    else
      render json: {
        error: 'Erro ao aprovar pedido',
        details: @order.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def reject
    authorize @order, :reject?
    if @order.update(status: 'rejected')
      # Enviar email de atualização de status
      OrderMailer.order_status_changed(@order).deliver_now
      render json: @order, status: :ok
    else
      render json: {
        error: 'Erro ao reprovar pedido',
        details: @order.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def complete
    authorize @order, :complete?
    if @order.update(status: 'completed')
      # Enviar email de atualização de status
      OrderMailer.order_status_changed(@order).deliver_now
      render json: @order, status: :ok
    else
      render json: {
        error: 'Erro ao completar pedido',
        details: @order.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  private

  def set_order
    @order = Order.includes(:user, order_items: :product).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Pedido não encontrado' }, status: :not_found
  end

  def order_params
    params.require(:order).permit(:delivery_address, :status)
  end

  def order_items_params
    params.permit(order_items: [:product_id, :quantity]).fetch(:order_items, [])
  end
end

