class OrderMailer < ApplicationMailer
  def order_created(order)
    @order = order
    @user = order.user
    @url = "http://example.com/orders/#{@order.id}"
    mail(to: @user.email, subject: "Seu pedido ##{@order.id} foi recebido")
  end

  def order_status_changed(order)
    @order = order
    @user = order.user
    @status = I18n.t("activerecord.attributes.order.statuses.#{@order.status}")
    @url = "http://example.com/orders/#{@order.id}"
    mail(to: @user.email, subject: "Atualização no seu pedido ##{@order.id}")
  end
end
