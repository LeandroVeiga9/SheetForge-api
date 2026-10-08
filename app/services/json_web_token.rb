# Codifica e decodifica JSON Web Tokens usados como access tokens.
#
# O access token é curto (padrão 30 min). A revogação de sessão é feita via
# refresh token (ver RefreshToken), já que um JWT não pode ser invalidado antes
# de expirar.
class JsonWebToken
  ALGORITHM = "HS256".freeze
  DEFAULT_EXP = 30.minutes

  class DecodeError < StandardError; end

  def self.secret
    Rails.application.secret_key_base
  end

  # Gera um access token para o payload informado.
  # payload deve ser um Hash explícito, ex.: encode({ user_id: 1 }).
  def self.encode(payload, exp = DEFAULT_EXP)
    now = Time.current
    claims = payload.merge(
      iat: now.to_i,
      exp: (now + exp).to_i
    )
    JWT.encode(claims, secret, ALGORITHM)
  end

  # Decodifica e valida o token. Lança DecodeError se inválido/expirado.
  def self.decode(token)
    decoded, = JWT.decode(token, secret, true, { algorithm: ALGORITHM })
    decoded.deep_symbolize_keys
  rescue JWT::ExpiredSignature
    raise DecodeError, "Token expirado"
  rescue JWT::DecodeError
    raise DecodeError, "Token inválido"
  end
end
