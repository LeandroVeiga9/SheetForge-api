# Autenticação baseada em access token JWT no header Authorization.
#
# Uso: incluir no controller e chamar `before_action :authenticate_user!`
# nas ações protegidas. Expõe `current_user`.
module Authenticatable
  extend ActiveSupport::Concern

  included do
    attr_reader :current_user
  end

  private

  def authenticate_user!
    payload = JsonWebToken.decode(bearer_token)
    @current_user = User.find(payload[:user_id])
  rescue JsonWebToken::DecodeError, ActiveRecord::RecordNotFound
    render json: { error: "Não autorizado" }, status: :unauthorized
  end

  def bearer_token
    header = request.headers["Authorization"].to_s
    header.start_with?("Bearer ") ? header.split(" ", 2).last : nil
  end
end
