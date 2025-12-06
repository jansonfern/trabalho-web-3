class OrderPolicy < ApplicationPolicy
  def index?
    true # Usuários autenticados podem listar pedidos
  end

  def show?
    user.admin? || user.manager? || record.user == user # Admin/Manager veem todos, cliente vê apenas os seus
  end

  def create?
    user.customer? # Apenas clientes podem criar pedidos
  end

  def update?
    user.admin? || user.manager? # Apenas admin ou manager podem atualizar pedidos
  end

  def destroy?
    user.admin? # Apenas admin pode deletar pedidos
  end

  def approve?
    user.admin? || user.manager? # Admin e manager podem aprovar pedidos
  end

  def reject?
    user.admin? || user.manager? # Admin e manager podem reprovar pedidos
  end

  def complete?
    user.admin? || user.manager? # Admin e manager podem completar pedidos
  end

  class Scope < Scope
    def resolve
      if user.admin? || user.manager?
        scope.all # Admin e manager veem todos os pedidos
      else
        scope.where(user: user) # Cliente vê apenas seus pedidos
      end
    end
  end
end

