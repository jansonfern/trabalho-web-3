require 'rails_helper'

RSpec.describe ProductPolicy, type: :policy do
  let(:admin_role) { Role.find_or_create_by!(name: 'admin', description: 'Administrador') }
  let(:manager_role) { Role.find_or_create_by!(name: 'manager', description: 'Gerente') }
  let(:customer_role) { Role.find_or_create_by!(name: 'customer', description: 'Cliente') }

  let(:admin) { User.create!(name: 'Admin', email: 'admin@test.com', password: 'password123', role: admin_role) }
  let(:manager) { User.create!(name: 'Manager', email: 'manager@test.com', password: 'password123', role: manager_role) }
  let(:customer) { User.create!(name: 'Customer', email: 'customer@test.com', password: 'password123', role: customer_role) }

  let(:product) { Product.create!(name: 'Test Product', description: 'Test', price: 10.0, stock_quantity: 5, category: 'Test', user: manager, status: 'pending') }

  subject { described_class }

  permissions :index?, :show? do
    it 'permite acesso para qualquer usuário' do
      expect(subject).to permit(admin, product)
      expect(subject).to permit(manager, product)
      expect(subject).to permit(customer, product)
    end
  end

  permissions :create?, :update? do
    it 'permite acesso para admin' do
      expect(subject).to permit(admin, Product)
    end

    it 'permite acesso para manager' do
      expect(subject).to permit(manager, Product)
    end

    it 'nega acesso para customer' do
      expect(subject).not_to permit(customer, Product)
    end
  end

  permissions :destroy? do
    it 'permite acesso apenas para admin' do
      expect(subject).to permit(admin, product)
    end

    it 'nega acesso para manager' do
      expect(subject).not_to permit(manager, product)
    end

    it 'nega acesso para customer' do
      expect(subject).not_to permit(customer, product)
    end
  end

  permissions :approve?, :reject? do
    it 'permite acesso apenas para admin' do
      expect(subject).to permit(admin, product)
    end

    it 'nega acesso para manager' do
      expect(subject).not_to permit(manager, product)
    end

    it 'nega acesso para customer' do
      expect(subject).not_to permit(customer, product)
    end
  end

  describe 'Scope' do
    let!(:admin_product) { Product.create!(name: 'Admin Product', description: 'Test', price: 10.0, stock_quantity: 5, category: 'Test', user: admin, status: 'approved') }
    let!(:manager_product) { Product.create!(name: 'Manager Product', description: 'Test', price: 10.0, stock_quantity: 5, category: 'Test', user: manager, status: 'pending') }
    let!(:customer_product) { Product.create!(name: 'Customer Product', description: 'Test', price: 10.0, stock_quantity: 0, category: 'Test', user: manager, status: 'approved') }

    it 'admin vê todos os produtos' do
      scope = Pundit.policy_scope(admin, Product)
      expect(scope).to include(admin_product, manager_product, customer_product)
    end

    it 'manager vê apenas seus produtos' do
      scope = Pundit.policy_scope(manager, Product)
      expect(scope).to include(manager_product, customer_product)
      expect(scope).not_to include(admin_product)
    end

    it 'customer vê apenas produtos aprovados e disponíveis' do
      scope = Pundit.policy_scope(customer, Product)
      expect(scope).to include(admin_product)
      expect(scope).not_to include(manager_product) # pending
      expect(scope).not_to include(customer_product) # sem estoque
    end
  end
end




