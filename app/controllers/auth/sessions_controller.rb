module Auth
  class SessionsController < BaseController
    # POST /auth/login
    def create
      user = User.find_by(email: params[:email].to_s.strip.downcase)

      if user&.authenticate(params[:password])
        render json: auth_response(user), status: :ok
      else
        render json: { error: "E-mail ou senha inválidos" }, status: :unauthorized
      end
    end

    # DELETE /auth/logout
    # Revoga o refresh token enviado, encerrando a sessão daquele dispositivo.
    def destroy
      record = RefreshToken.find_active(params[:refresh_token])
      record&.revoke!
      head :no_content
    end
  end
end
