class AuthenticationController < ApplicationController
  include Authenticable
  skip_before_action :authenticate_request!, only: [:login, :register]

  def register
    user = User.new(user_params)
    user.role = Role.find_by(name: 'customer') # Novo usuário é sempre customer

    if user.save
      token = JwtService.encode({ user_id: user.id })
      render json: {
        user: user.as_json(except: [:password_digest]),
        token: token,
        message: 'Usuário criado com sucesso'
      }, status: :created
    else
      render json: {
        error: 'Erro ao criar usuário',
        details: user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def login
    email = login_params[:email]
    password = login_params[:password]
    user = User.find_by(email: email)

    if user&.authenticate(password)
      token = JwtService.encode({ user_id: user.id })
      render json: {
        user: user.as_json(except: [:password_digest]),
        token: token,
        message: 'Login realizado com sucesso'
      }, status: :ok
    else
      render json: {
        error: 'Email ou senha inválidos'
      }, status: :unauthorized
    end
  end

  def me
    render json: {
      user: current_user.as_json(except: [:password_digest])
    }, status: :ok
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end

  def login_params
    params.permit(:email, :password)
  end
end
