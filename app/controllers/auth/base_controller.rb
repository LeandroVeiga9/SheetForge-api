module Auth
  class BaseController < ApplicationController
    private

    # Monta a resposta padrão de autenticação: access token + refresh token
    # + dados públicos do usuário.
    def auth_response(user)
      _refresh_record, raw_refresh = RefreshToken.generate_for(user)

      {
        token: JsonWebToken.encode({ user_id: user.id }),
        refresh_token: raw_refresh,
        user: user_payload(user)
      }
    end

    def user_payload(user)
      {
        id: user.id.to_s,
        name: user.name,
        email: user.email
      }
    end
  end
end
