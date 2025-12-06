class JwtService
  ALGORITHM = 'HS256'
  EXPIRATION_TIME = 1.hour

  class << self
    def encode(payload)
      payload[:exp] = Time.current.to_i + EXPIRATION_TIME.to_i
      payload[:iat] = Time.current.to_i
      JWT.encode(payload, secret, ALGORITHM)
    end

    def decode(token)
      decoded = JWT.decode(token, secret, true, { algorithm: ALGORITHM })
      decoded[0].with_indifferent_access
    rescue JWT::ExpiredSignature
      raise JWT::ExpiredSignature, 'Token expirado'
    rescue JWT::DecodeError => e
      raise JWT::DecodeError, 'Token inválido'
    end

    private

    def secret
      ENV.fetch('JWT_SECRET') do
        raise 'JWT_SECRET não configurado. Configure a variável de ambiente JWT_SECRET.'
      end
    end
  end
end

