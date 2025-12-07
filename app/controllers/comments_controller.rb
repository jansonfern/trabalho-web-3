class CommentsController < ApplicationController
  include Authenticable
  before_action :set_comment, only: [:show, :update, :destroy]

  def index
    @comments = policy_scope(Comment).includes(:user, :product)
    @comments = @comments.where(product_id: comment_filter_params[:product_id]) if comment_filter_params[:product_id].present?
    render json: @comments.as_json(include: [:user, :product]), status: :ok
  end

  def show
    authorize @comment
    render json: @comment.as_json(include: [:user, :product]), status: :ok
  end

  def create
    @comment = Comment.new(comment_params)
    @comment.user = current_user
    authorize @comment

    if @comment.save
      render json: @comment.as_json(include: [:user, :product]), status: :created
    else
      render json: {
        error: 'Erro ao criar comentário',
        details: @comment.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    authorize @comment
    if @comment.update(comment_params)
      render json: @comment.as_json(include: [:user, :product]), status: :ok
    else
      render json: {
        error: 'Erro ao atualizar comentário',
        details: @comment.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @comment
    @comment.destroy
    render json: { message: 'Comentário deletado com sucesso' }, status: :ok
  end

  private

  def set_comment
    @comment = Comment.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Comentário não encontrado' }, status: :not_found
  end

  def comment_params
    params.require(:comment).permit(:content, :product_id)
  end

  def comment_filter_params
    params.permit(:product_id)
  end
end

