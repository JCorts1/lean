class Api::V1::UsersController < ApplicationController
  before_action :require_authentication, except: [:create]
  
  def create
    user = User.new(user_params)
    
    if user.save
      token = JWT.encode({ user_id: user.id }, Rails.application.secret_key_base, 'HS256')
      render json: { token: token, user: user_data(user) }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
    render json: { user: user_data(current_user) }
  end

  def update
    if current_user.update(user_params)
      render json: { user: user_data(current_user) }
    else
      render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :name)
  end

  def user_data(user)
    {
      id: user.id,
      email: user.email,
      name: user.name
    }
  end
end
