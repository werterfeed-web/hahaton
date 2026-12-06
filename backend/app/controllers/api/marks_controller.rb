module Api
  class MarksController < ApplicationController
    before_action :require_student!

    def create
      outcome = AttendanceVerifier.new(
        student: current_user,
        device_id: params[:device_id],
        token: params[:token],
        client_time: params[:client_time],
        signature: params[:signature],
        ip: request.remote_ip,
        network_override: demo_network_override
      ).call

      render json: { status: outcome.status, reason: outcome.reason,
                     checkpoint: outcome.checkpoint },
             status: outcome.status == :rejected ? :unprocessable_entity : :ok
    end

    private
    def demo_network_override
      return nil unless Clock.demo_mode? && params.key?(:demo_in_network)

      ActiveModel::Type::Boolean.new.cast(params[:demo_in_network])
    end
  end
end