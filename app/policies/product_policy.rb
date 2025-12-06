class ProductPolicy < ApplicationPolicy
  def index?
    true # Qualquer usuário pode listar produtos
  end

  def show?
    true # Qualquer usuário pode ver detalhes do produto
  end

  def create?
    user.admin? || user.manager? # Apenas admin ou manager podem criar produtos
  end

  def update?
    user.admin? || user.manager? # Apenas admin ou manager podem atualizar produtos
  end

  def destroy?
    user.admin? # Apenas admin pode deletar produtos
  end

  def approve?
    user.admin? # Apenas admin pode aprovar produtos
  end

  def reject?
    user.admin? # Apenas admin pode reprovar produtos
  end

  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.manager?
        scope.where(user: user) # Manager vê apenas seus produtos
      else
        scope.approved.available # Clientes veem apenas produtos aprovados e disponíveis
      end
    end
  end
end

