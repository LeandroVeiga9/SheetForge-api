class MeController < ApplicationController
  include Authenticatable

  before_action :authenticate_user!

  # GET /me
  def show
    render json: {
      id: current_user.id.to_s,
      name: current_user.name,
      email: current_user.email
    }
  end
end
