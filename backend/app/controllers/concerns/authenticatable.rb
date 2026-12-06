module Authenticatable
  extend ActiveSupport::Concern
  include ActionController::HttpAuthentication::Token::ControllerMethods

  private
  def current_user
    return @current_user if defined?(@current_user)

    @current_user = authenticate_with_http_token { |token, _| AuthSession.find_user(token) }
  end

  def require_student!
    render_unauthorized unless current_user.is_a?(Student)
  end

  def require_teacher!
    render_unauthorized unless current_user.is_a?(Teacher)
  end

  def render_unauthorized
    render json: { error: "unauthorized" }, status: :unauthorized
  end
end