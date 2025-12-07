require 'swagger_helper'

RSpec.describe 'Orders API', type: :request do
  before do
    ENV['JWT_SECRET'] = 'test_secret_key_minimum_32_characters_long_for_testing'
    @customer_role = Role.find_or_create_by!(name: 'customer', description: 'Cliente')
    @admin_role = Role.find_or_create_by!(name: 'admin', description: 'Administrador')
    @customer = User.create!(name: 'Customer', email: 'customer@test.com', password: 'password123', role: @customer_role)
    @admin = User.create!(name: 'Admin', email: 'admin@test.com', password: 'password123', role: @admin_role)
    @product = Product.create!(name: 'Test Product', description: 'Test', price: 10.0, stock_quantity: 10, category: 'Test', user: @admin, status: 'approved')
  end

  path '/orders' do
    get 'Lista pedidos' do
      tags 'Orders'
      produces 'application/json'
      security [Bearer: []]

      response '200', 'Lista de pedidos' do
        let(:Authorization) { "Bearer #{JwtService.encode({ user_id: @customer.id })}" }
        run_test!
      end
    end

    post 'Cria um novo pedido' do
      tags 'Orders'
      consumes 'application/json'
      produces 'application/json'
      security [Bearer: []]
      parameter name: :order, in: :body, schema: {
        type: :object,
        properties: {
          order: {
            type: :object,
            properties: {
              delivery_address: { type: :string },
              order_items: {
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    product_id: { type: :integer },
                    quantity: { type: :integer }
                  }
                }
              }
            }
          }
        }
      }

      response '201', 'Pedido criado' do
        let(:Authorization) { "Bearer #{JwtService.encode({ user_id: @customer.id })}" }
        let(:order) do
          {
            order: {
              delivery_address: '123 Test St',
              order_items: [
                { product_id: @product.id, quantity: 2 }
              ]
            }
          }
        end
        run_test!
      end
    end
  end

  path '/orders/{id}' do
    parameter name: :id, in: :path, type: :string

    get 'Mostra um pedido' do
      tags 'Orders'
      produces 'application/json'
      security [Bearer: []]

      response '200', 'Pedido encontrado' do
        let(:Authorization) { "Bearer #{JwtService.encode({ user_id: @customer.id })}" }
        let(:order) { Order.create!(user: @customer, status: 'pending', total_amount: 0) }
        let(:id) { order.id }
        run_test!
      end
    end
  end

  path '/orders/{id}/approve' do
    parameter name: :id, in: :path, type: :string

    post 'Aprova um pedido' do
      tags 'Orders'
      produces 'application/json'
      security [Bearer: []]

      response '200', 'Pedido aprovado' do
        let(:Authorization) { "Bearer #{JwtService.encode({ user_id: @admin.id })}" }
        let(:order) { Order.create!(user: @customer, status: 'pending', total_amount: 0) }
        let(:id) { order.id }
        run_test!
      end
    end
  end
end




