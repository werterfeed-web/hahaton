module Api
  class SessionsController < ApplicationController
    rate_limit to: 30, within: 1.minute, only: :create

    def create
      user = find_user

      if user&.authenticate(params[:password].to_s)
        render json: login_payload(user, AuthSession.start_for(user))
      else
        render json: { error: "invalid_credentials" }, status: :unauthorized
      end
    end

    def destroy
      authenticate_with_http_token { |token, _| AuthSession.revoke(token) }
      head :no_content
    end

    private

    def find_user
      login = params[:login].to_s.strip
      if params[:role].to_s == "teacher"
        ::Teacher.find_by(login: login)
      else
        ::Student.find_by(login: login)
      end
    end

    def login_payload(user, token)
      payload = { token: token, name: user.full_name,
                  role: user.is_a?(::Teacher) ? "teacher" : "student" }
      if user.is_a?(::Student)
        payload[:has_active_device] = user.devices.where(status: "active").exists?
      end
      payload
    end
  end
end