class UserPolicy < ApplicationPolicy
  def index?
    user.admin? || user.manager? # Apenas admin e manager podem listar usuários
  end

  def show?
    user.admin? || user.manager? || record == user # Admin/Manager veem todos, usuário vê apenas seu perfil
  end

  def create?
    true # Qualquer um pode se cadastrar (registro público)
  end

  def update?
    user.admin? || record == user # Admin pode atualizar qualquer usuário, usuário pode atualizar seu perfil
  end

  def destroy?
    user.admin? # Apenas admin pode deletar usuários
  end

  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.manager?
        scope.where(role: Role.find_by(name: 'customer')) # Manager vê apenas clientes
      else
        scope.where(id: user.id) # Cliente vê apenas seu perfil
      end
    end
  end
end

