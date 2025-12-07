class NotificationsController < ApplicationController
  include Authenticable

  def index
    @notifications = current_user.notifications.order(created_at: :desc)
    render json: @notifications, status: :ok
  end

  def show
    @notification = current_user.notifications.find(params[:id])
    render json: @notification, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Notificação não encontrada' }, status: :not_found
  end

  def mark_as_read
    @notification = current_user.notifications.find(params[:id])
    @notification.mark_as_read!
    render json: @notification, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Notificação não encontrada' }, status: :not_found
  end

  def mark_all_as_read
    current_user.notifications.unread.update_all(read: true)
    render json: { message: 'Todas as notificações foram marcadas como lidas' }, status: :ok
  end
end

