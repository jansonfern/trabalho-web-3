class ProductsController < ApplicationController
  include Authenticable
  before_action :set_product, only: [:show, :update, :destroy, :approve, :reject]

  def index
    @products = policy_scope(Product).includes(:user)
    render json: @products, status: :ok
  end

  def show
    authorize @product
    render json: @product, status: :ok
  end

  def create
    @product = Product.new(product_params)
    @product.user = current_user
    authorize @product

    if @product.save
      render json: @product, status: :created
    else
      render json: {
        error: 'Erro ao criar produto',
        details: @product.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    authorize @product
    if @product.update(product_params)
      render json: @product, status: :ok
    else
      render json: {
        error: 'Erro ao atualizar produto',
        details: @product.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @product
    @product.destroy
    render json: { message: 'Produto deletado com sucesso' }, status: :ok
  end

  def approve
    authorize @product, :approve?
    if @product.update(status: 'approved')
      render json: @product, status: :ok
    else
      render json: {
        error: 'Erro ao aprovar produto',
        details: @product.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def reject
    authorize @product, :reject?
    if @product.update(status: 'rejected')
      render json: @product, status: :ok
    else
      render json: {
        error: 'Erro ao reprovar produto',
        details: @product.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Produto não encontrado' }, status: :not_found
  end

  def product_params
    params.require(:product).permit(:name, :description, :price, :stock_quantity, :category, :status)
  end
end

