module Api
  class DemoController < ApplicationController
    before_action :require_demo_mode!

    def clock
      render json: { now: Clock.now.iso8601 }
    end

    def advance
      Clock.advance(params[:minutes].to_i)
      render json: { now: Clock.now.iso8601 }
    end

    def reset
      Clock.reset
      render json: { now: Clock.now.iso8601 }
    end

    private

    def require_demo_mode!
      head :forbidden unless Clock.demo_mode?
    end
  end
end