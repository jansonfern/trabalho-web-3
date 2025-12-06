class CommentPolicy < ApplicationPolicy
  def index?
    true # Qualquer usuário pode listar comentários
  end

  def show?
    true # Qualquer usuário pode ver comentários
  end

  def create?
    user.customer? # Apenas clientes podem criar comentários
  end

  def update?
    user.admin? || record.user == user # Admin ou dono do comentário podem atualizar
  end

  def destroy?
    user.admin? || record.user == user # Admin ou dono do comentário podem deletar
  end

  class Scope < Scope
    def resolve
      scope.all # Todos podem ver todos os comentários
    end
  end
end

