module Authenticable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request!
  end

  private

  def authenticate_request!
    token = extract_token_from_header
    unless token
      render json: { error: 'Token não fornecido' }, status: :unauthorized
      return
    end

    decoded_token = JwtService.decode(token)
    @current_user = User.find(decoded_token[:user_id])
  rescue JWT::ExpiredSignature
    render json: { error: 'Token expirado' }, status: :unauthorized
  rescue JWT::DecodeError => e
    render json: { error: 'Token inválido' }, status: :unauthorized
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Usuário não encontrado' }, status: :unauthorized
  end

  def extract_token_from_header
    auth_header = request.headers['Authorization']
    return nil unless auth_header

    auth_header.split(' ').last if auth_header.start_with?('Bearer ')
  end

  def current_user
    @current_user
  end
end

