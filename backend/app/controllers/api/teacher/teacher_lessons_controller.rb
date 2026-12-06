module Api
  class TeacherLessonsController < ApplicationController
    before_action :require_teacher!

    def index
      lessons = current_user.lessons.includes(:group, :room).order(:starts_at)
      render json: lessons.map { |l|
        { id: l.id, subject: l.subject, group: l.group.name, room: l.room.name,
          starts_at: l.starts_at.iso8601, ends_at: l.ends_at.iso8601 }
      }
    end

    def qr
      lesson = current_user.lessons.find_by(id: params[:id])
      return render json: { error: "not_found" }, status: :not_found unless lesson

      at = Clock.now
      checkpoint = CheckpointWindowCalculator.new(lesson).active_checkpoint(at: at)

      if checkpoint
        render json: { active: true, checkpoint: checkpoint,
                       token: QrTokenService.generate(lesson, at: at),
                       expires_in: AttendanceConfig::QR_TTL.to_i - (at.to_i % AttendanceConfig::QR_TTL.to_i),
                       server_time: at.iso8601 }
      else
        render json: { active: false, server_time: at.iso8601 }
      end
    end
  end
end