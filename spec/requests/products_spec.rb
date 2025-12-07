require 'swagger_helper'

RSpec.describe 'Products API', type: :request do
  before do
    ENV['JWT_SECRET'] = 'test_secret_key_minimum_32_characters_long_for_testing'
    @admin_role = Role.find_or_create_by!(name: 'admin', description: 'Administrador')
    @manager_role = Role.find_or_create_by!(name: 'manager', description: 'Gerente')
    @admin = User.create!(name: 'Admin', email: 'admin@test.com', password: 'password123', role: @admin_role)
    @token = JwtService.encode({ user_id: @admin.id })
  end

  path '/products' do
    get 'Lista produtos' do
      tags 'Products'
      produces 'application/json'
      security [Bearer: []]

      response '200', 'Lista de produtos' do
        let(:Authorization) { "Bearer #{@token}" }
        run_test!
      end
    end

    post 'Cria um novo produto' do
      tags 'Products'
      consumes 'application/json'
      produces 'application/json'
      security [Bearer: []]
      parameter name: :product, in: :body, schema: {
        type: :object,
        properties: {
          product: {
            type: :object,
            properties: {
              name: { type: :string },
              description: { type: :string },
              price: { type: :number },
              stock_quantity: { type: :integer },
              category: { type: :string }
            },
            required: ['name', 'description', 'price', 'stock_quantity', 'category']
          }
        }
      }

      response '201', 'Produto criado' do
        let(:Authorization) { "Bearer #{@token}" }
        let(:product) do
          {
            product: {
              name: 'Test Product',
              description: 'Test Description',
              price: 10.0,
              stock_quantity: 5,
              category: 'Test'
            }
          }
        end
        run_test!
      end

      response '401', 'Não autorizado' do
        let(:Authorization) { 'Bearer invalid' }
        let(:product) { { product: { name: 'Test' } } }
        run_test!
      end
    end
  end

  path '/products/{id}' do
    parameter name: :id, in: :path, type: :string

    get 'Mostra um produto' do
      tags 'Products'
      produces 'application/json'
      security [Bearer: []]

      response '200', 'Produto encontrado' do
        let(:Authorization) { "Bearer #{@token}" }
        let(:id) { Product.create!(name: 'Test', description: 'Test', price: 10.0, stock_quantity: 5, category: 'Test', user: @admin).id }
        run_test!
      end

      response '404', 'Produto não encontrado' do
        let(:Authorization) { "Bearer #{@token}" }
        let(:id) { '999' }
        run_test!
      end
    end
  end

  path '/products/{id}/approve' do
    parameter name: :id, in: :path, type: :string

    post 'Aprova um produto' do
      tags 'Products'
      produces 'application/json'
      security [Bearer: []]

      response '200', 'Produto aprovado' do
        let(:Authorization) { "Bearer #{@token}" }
        let(:id) { Product.create!(name: 'Test', description: 'Test', price: 10.0, stock_quantity: 5, category: 'Test', user: @admin, status: 'pending').id }
        run_test!
      end
    end
  end
end




