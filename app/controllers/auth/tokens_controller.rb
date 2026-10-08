module Auth
  class TokensController < BaseController
    # POST /auth/refresh
    # Troca um refresh token válido por um novo access token.
    # Faz rotação: o refresh token usado é revogado e um novo é emitido.
    def refresh
      record = RefreshToken.find_active(params[:refresh_token])

      if record.nil?
        return render json: { error: "Refresh token inválido ou expirado" },
                      status: :unauthorized
      end

      user = record.user
      record.revoke!

      render json: auth_response(user), status: :ok
    end
  end
end
