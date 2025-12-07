require 'rails_helper'

RSpec.describe JwtService, type: :service do
  before do
    ENV['JWT_SECRET'] = 'test_secret_key_minimum_32_characters_long_for_testing'
  end

  describe '.encode' do
    it 'gera um token JWT válido' do
      payload = { user_id: 1 }
      token = JwtService.encode(payload)
      
      expect(token).to be_a(String)
      expect(token.split('.').length).to eq(3) # JWT tem 3 partes
    end

    it 'inclui exp (expiração) no payload' do
      payload = { user_id: 1 }
      token = JwtService.encode(payload)
      decoded = JWT.decode(token, ENV['JWT_SECRET'], true, { algorithm: 'HS256' })
      
      expect(decoded[0]['exp']).to be_present
      expect(decoded[0]['exp']).to be > Time.current.to_i
    end

    it 'inclui iat (issued at) no payload' do
      payload = { user_id: 1 }
      token = JwtService.encode(payload)
      decoded = JWT.decode(token, ENV['JWT_SECRET'], true, { algorithm: 'HS256' })
      
      expect(decoded[0]['iat']).to be_present
      expect(decoded[0]['iat']).to be <= Time.current.to_i
    end

    it 'usa algoritmo HS256' do
      payload = { user_id: 1 }
      token = JwtService.encode(payload)
      header = JWT.decode(token, nil, false)[1]
      
      expect(header['alg']).to eq('HS256')
    end
  end

  describe '.decode' do
    let(:payload) { { user_id: 1 } }
    let(:token) { JwtService.encode(payload) }

    it 'decodifica um token válido' do
      decoded = JwtService.decode(token)
      
      expect(decoded[:user_id]).to eq(1)
      expect(decoded[:user_id]).to eq(decoded['user_id']) # with_indifferent_access
    end

    it 'levanta exceção para token expirado' do
      expired_payload = { user_id: 1, exp: Time.current.to_i - 3600 }
      expired_token = JWT.encode(expired_payload, ENV['JWT_SECRET'], 'HS256')
      
      expect {
        JwtService.decode(expired_token)
      }.to raise_error(JWT::ExpiredSignature)
    end

    it 'levanta exceção para token inválido' do
      invalid_token = 'invalid.token.here'
      
      expect {
        JwtService.decode(invalid_token)
      }.to raise_error(JWT::DecodeError)
    end

    it 'levanta exceção para token com assinatura inválida' do
      wrong_secret_token = JWT.encode(payload, 'wrong_secret', 'HS256')
      
      expect {
        JwtService.decode(wrong_secret_token)
      }.to raise_error(JWT::DecodeError)
    end

    it 'retorna hash com acesso indiferente a símbolos e strings' do
      decoded = JwtService.decode(token)
      
      expect(decoded[:user_id]).to eq(1)
      expect(decoded['user_id']).to eq(1)
    end
  end

  describe 'segredo JWT' do
    it 'usa JWT_SECRET da variável de ambiente' do
      ENV['JWT_SECRET'] = 'custom_secret_key_minimum_32_characters_long'
      payload = { user_id: 1 }
      token = JwtService.encode(payload)
      
      # Deve decodificar com sucesso usando o mesmo secret
      decoded = JWT.decode(token, ENV['JWT_SECRET'], true, { algorithm: 'HS256' })
      expect(decoded[0]['user_id']).to eq(1)
    end

    it 'levanta erro se JWT_SECRET não estiver configurado' do
      original_secret = ENV['JWT_SECRET']
      ENV.delete('JWT_SECRET')
      
      expect {
        JwtService.encode({ user_id: 1 })
      }.to raise_error(RuntimeError, /JWT_SECRET não configurado/)
      
      ENV['JWT_SECRET'] = original_secret
    end
  end
end




