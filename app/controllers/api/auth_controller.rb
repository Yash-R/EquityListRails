module Api
  class AuthController < ApplicationController
    skip_forgery_protection
    
    def signup
      user = User.new(user_params)
      if user.save
        token = encode_token({ user_id: user.id })
        render json: { user: user, token: token }, status: :created
      else
        render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def login
      user = User.find_by(email: params[:email])
      
      if user&.authenticate(params[:password])
        token = encode_token({ user_id: user.id })
        render json: { user: user, token: token }
      else
        render json: { error: "Invalid email or password" }, status: :unauthorized
      end
    end

    def me
      if current_user
        render json: current_user
      else
        render json: { error: "Not logged in" }, status: :unauthorized
      end
    end

    private

    def user_params
      params.require(:user).permit(:name, :email, :password, :password_confirmation)
    end
  end
end
