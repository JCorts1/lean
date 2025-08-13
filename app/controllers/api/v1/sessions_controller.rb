class Api::V1::SessionsController < ApplicationController
  def create
    user = User.find_by(email: params[:email])
    
    if user&.authenticate(params[:password])
      token = JWT.encode({ user_id: user.id }, Rails.application.secret_key_base, 'HS256')
      render json: { token: token, user: user_data(user) }
    else
      render json: { error: 'Invalid credentials' }, status: :unauthorized
    end
  end

  private

  def user_data(user)
    {
      id: user.id,
      email: user.email,
      name: user.name
    }
  end
end
