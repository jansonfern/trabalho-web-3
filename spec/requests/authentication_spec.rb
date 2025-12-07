require 'swagger_helper'

RSpec.describe 'Authentication API', type: :request do
  before do
    ENV['JWT_SECRET'] = 'test_secret_key_minimum_32_characters_long_for_testing'
    Role.find_or_create_by!(name: 'customer', description: 'Cliente')
  end

  path '/auth/register' do
    post 'Registra um novo usuário' do
      tags 'Authentication'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :user, in: :body, schema: {
        type: :object,
        properties: {
          user: {
            type: :object,
            properties: {
              name: { type: :string },
              email: { type: :string },
              password: { type: :string },
              password_confirmation: { type: :string }
            },
            required: ['name', 'email', 'password', 'password_confirmation']
          }
        }
      }

      response '201', 'Usuário criado com sucesso' do
        let(:user) do
          {
            user: {
              name: 'Test User',
              email: 'test@example.com',
              password: 'password123',
              password_confirmation: 'password123'
            }
          }
        end
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['token']).to be_present
          expect(data['user']['email']).to eq('test@example.com')
        end
      end

      response '422', 'Erro de validação' do
        let(:user) { { user: { name: '', email: 'invalid' } } }
        run_test!
      end
    end
  end

  path '/auth/login' do
    post 'Realiza login' do
      tags 'Authentication'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string }
        },
        required: ['email', 'password']
      }

      response '200', 'Login realizado com sucesso' do
        let(:role) { Role.find_or_create_by!(name: 'customer', description: 'Cliente') }
        let(:user) do
          User.create!(
            name: 'Test User',
            email: 'test@example.com',
            password: 'password123',
            role: role
          )
        end
        let(:credentials) { { email: user.email, password: 'password123' } }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['token']).to be_present
          expect(data['user']['email']).to eq(user.email)
        end
      end

      response '401', 'Credenciais inválidas' do
        let(:credentials) { { email: 'wrong@example.com', password: 'wrong' } }
        run_test!
      end
    end
  end

  path '/auth/me' do
    get 'Retorna dados do usuário autenticado' do
      tags 'Authentication'
      produces 'application/json'
      security [Bearer: []]

      response '200', 'Dados do usuário' do
        let(:role) { Role.find_or_create_by!(name: 'customer', description: 'Cliente') }
        let(:user) do
          User.create!(
            name: 'Test User',
            email: 'test@example.com',
            password: 'password123',
            role: role
          )
        end
        let(:Authorization) { "Bearer #{JwtService.encode({ user_id: user.id })}" }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['user']['id']).to eq(user.id)
        end
      end

      response '401', 'Não autorizado' do
        let(:Authorization) { 'Bearer invalid_token' }
        run_test!
      end
    end
  end
end




