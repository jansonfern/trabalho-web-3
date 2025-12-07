class UsersController < ApplicationController
  include Authenticable
  before_action :set_user, only: [:show, :update, :destroy]

  def index
    @users = policy_scope(User)
    render json: @users.as_json(except: [:password_digest]), status: :ok
  end

  def show
    authorize @user
    render json: @user.as_json(except: [:password_digest]), status: :ok
  end

  def create
    @user = User.new(user_params)
    authorize @user

    if @user.save
      render json: @user.as_json(except: [:password_digest]), status: :created
    else
      render json: {
        error: 'Erro ao criar usuário',
        details: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    authorize @user
    if @user.update(user_params)
      render json: @user.as_json(except: [:password_digest]), status: :ok
    else
      render json: {
        error: 'Erro ao atualizar usuário',
        details: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @user
    @user.destroy
    render json: { message: 'Usuário deletado com sucesso' }, status: :ok
  end

  private

  def set_user
    @user = User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Usuário não encontrado' }, status: :not_found
  end

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :role_id)
  end
end

