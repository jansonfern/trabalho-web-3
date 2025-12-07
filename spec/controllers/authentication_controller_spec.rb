require 'rails_helper'

RSpec.describe AuthenticationController, type: :controller do
  before do
    ENV['JWT_SECRET'] = 'test_secret_key_minimum_32_characters_long_for_testing'
    @request.headers['Content-Type'] = 'application/json'
  end

  let(:role) { Role.find_or_create_by!(name: 'customer', description: 'Cliente') }
  let(:user_params) do
    {
      user: {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123',
        password_confirmation: 'password123'
      }
    }
  end

  describe 'POST #register' do
    context 'com parâmetros válidos' do
      it 'cria um novo usuário' do
        expect {
          post :register, params: user_params
        }.to change(User, :count).by(1)
      end

      it 'retorna status 201' do
        post :register, params: user_params
        expect(response).to have_http_status(:created)
      end

      it 'retorna token JWT' do
        post :register, params: user_params
        json_response = JSON.parse(response.body)
        expect(json_response['token']).to be_present
      end

      it 'retorna dados do usuário sem password_digest' do
        post :register, params: user_params
        json_response = JSON.parse(response.body)
        expect(json_response['user']['email']).to eq('test@example.com')
        expect(json_response['user']).not_to have_key('password_digest')
      end

      it 'atribui role customer ao novo usuário' do
        post :register, params: user_params
        user = User.find_by(email: 'test@example.com')
        expect(user.role.name).to eq('customer')
      end

      it 'envia email de boas-vindas' do
        expect(UserMailer).to receive(:welcome_email).and_return(double(deliver_now: true))
        post :register, params: user_params
      end
    end

    context 'com parâmetros inválidos' do
      it 'não cria usuário com email duplicado' do
        User.create!(name: 'Existing', email: 'test@example.com', password: 'password123', role: role)
        
        expect {
          post :register, params: user_params
        }.not_to change(User, :count)
      end

      it 'retorna status 422' do
        User.create!(name: 'Existing', email: 'test@example.com', password: 'password123', role: role)
        post :register, params: user_params
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'retorna mensagens de erro' do
        post :register, params: { user: { name: '', email: 'invalid', password: '123' } }
        json_response = JSON.parse(response.body)
        expect(json_response['details']).to be_present
      end
    end
  end

  describe 'POST #login' do
    let(:user) do
      User.create!(
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123',
        role: role
      )
    end

    context 'com credenciais válidas' do
      it 'retorna status 200' do
        post :login, params: { email: user.email, password: 'password123' }
        expect(response).to have_http_status(:ok)
      end

      it 'retorna token JWT' do
        post :login, params: { email: user.email, password: 'password123' }
        json_response = JSON.parse(response.body)
        expect(json_response['token']).to be_present
      end

      it 'retorna dados do usuário' do
        post :login, params: { email: user.email, password: 'password123' }
        json_response = JSON.parse(response.body)
        expect(json_response['user']['email']).to eq(user.email)
      end
    end

    context 'com credenciais inválidas' do
      it 'retorna status 401 para senha incorreta' do
        post :login, params: { email: user.email, password: 'wrong_password' }
        expect(response).to have_http_status(:unauthorized)
      end

      it 'retorna status 401 para email não encontrado' do
        post :login, params: { email: 'nonexistent@example.com', password: 'password123' }
        expect(response).to have_http_status(:unauthorized)
      end

      it 'retorna mensagem de erro' do
        post :login, params: { email: user.email, password: 'wrong_password' }
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to be_present
      end
    end
  end

  describe 'GET #me' do
    let(:user) do
      User.create!(
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123',
        role: role
      )
    end

    let(:token) { JwtService.encode({ user_id: user.id }) }

    before do
      @request.headers['Authorization'] = "Bearer #{token}"
    end

    it 'retorna dados do usuário autenticado' do
      get :me
      json_response = JSON.parse(response.body)
      expect(json_response['user']['id']).to eq(user.id)
      expect(json_response['user']['email']).to eq(user.email)
    end

    it 'retorna status 200' do
      get :me
      expect(response).to have_http_status(:ok)
    end
  end
end

