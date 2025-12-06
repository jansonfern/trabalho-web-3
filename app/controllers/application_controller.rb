class ApplicationController < ActionController::API
  include Pundit::Authorization
  include HttpAcceptLanguage::AutoLocale
  
  before_action :set_locale

  rescue_from Pundit::NotAuthorizedError, with: :render_unauthorized
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
  rescue_from JWT::ExpiredSignature, with: :render_token_expired
  rescue_from JWT::DecodeError, with: :render_token_invalid

  private

  def render_unauthorized
    render json: { error: 'Não autorizado' }, status: :unauthorized
  end

  def render_not_found(exception)
    render json: { error: exception.message || 'Recurso não encontrado' }, status: :not_found
  end

  def render_unprocessable_entity(exception)
    render json: { 
      error: 'Erro de validação',
      details: exception.record.errors.full_messages 
    }, status: :unprocessable_entity
  end

  def render_token_expired
    render json: { error: 'Token expirado' }, status: :unauthorized
  end

  def render_token_invalid
    render json: { error: 'Token inválido' }, status: :unauthorized
  end

  def render_error(message, status = :unprocessable_entity)
    render json: { error: message }, status: status
  end
  
  private
  
  def set_locale
    I18n.locale = http_accept_language.compatible_language_from(I18n.available_locales) || I18n.default_locale
  end
  
  def default_url_options
    { locale: I18n.locale }
  end
end
