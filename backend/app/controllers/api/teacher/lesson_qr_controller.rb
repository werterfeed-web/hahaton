module Api
  module Teacher
    class LessonQrController < ApplicationController
      before_action :require_login

      def show
        lesson = current_teacher.lessons.find(params[:lesson_id])

        now = Clock.now

        unless now >= lesson.starts_at && now < lesson.ends_at
          return render json: {
            active: false
          }
        end

        checkpoint = CheckpointWindowCalculator
          .new(lesson)
          .active_checkpoint(at: now)

        unless checkpoint
          return render json: {
            active: false
          }
        end

        token = QrTokenService.generate(
          lesson,
          at: now
        )

        expires_in = 10 - (now.to_i % 10)

        render json: {
          active: true,
          token: token,
          checkpoint: checkpoint,
          expires_in: expires_in
        }
      rescue ActiveRecord::RecordNotFound
        render json: {
          error: "Занятие не найдено"
        }, status: :not_found
      end
    end
  end
end