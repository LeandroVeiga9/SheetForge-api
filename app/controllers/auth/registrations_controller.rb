module Auth
  class RegistrationsController < BaseController
    # POST /auth/register
    def create
      user = User.new(user_params)

      if user.save
        render json: auth_response(user), status: :created
      else
        render json: { errors: user.errors.full_messages }, status: :unprocessable_content
      end
    end

    private

    def user_params
      params.permit(:name, :email, :password)
    end
  end
end
