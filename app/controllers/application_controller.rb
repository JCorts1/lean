class ApplicationController < ActionController::API

  private

  def current_user
    return @current_user if @current_user

    if request.headers['Authorization'].present?
      token = request.headers['Authorization'].split(' ').last
      begin
        decoded = JWT.decode(token, Rails.application.secret_key_base, true, { algorithm: 'HS256' })
        @current_user = User.find(decoded[0]['user_id'])
      rescue JWT::DecodeError, ActiveRecord::RecordNotFound
        nil
      end
    end
  end

  def require_authentication
    unless current_user
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end
  end
end
