require "openssl"
require "base64"

module Api
  class DevicesController < ApplicationController
    before_action :require_student!

    def create
      public_key = params[:public_key].to_s
      return render_error("invalid_public_key", :unprocessable_entity) unless valid_p256?(public_key)

      if current_user.devices.where(status: "active").exists?
        return render_error("already_bound", :conflict)
      end

      device = current_user.devices.create!(
        public_key: public_key, status: "active", bound_at: Clock.now
      )
      render json: { device_id: device.id }, status: :created
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      render_error("already_bound", :conflict)
    end

    private

    def render_error(code, status)
      render json: { error: code }, status: status
    end

    def valid_p256?(b64)
      key = OpenSSL::PKey.read(Base64.strict_decode64(b64))
      key.is_a?(OpenSSL::PKey::EC) && key.group.curve_name == "prime256v1" && !key.private?
    rescue ArgumentError, OpenSSL::OpenSSLError
      false
    end
  end
end