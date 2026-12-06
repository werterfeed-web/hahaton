class AttendanceMark < ApplicationRecord
  belongs_to :lesson
  belongs_to :student
  belongs_to :device, optional: true
  belongs_to :marked_by_teacher, class_name: "Teacher", optional: true

  validates :channel, inclusion: { in: %w[browser teacher] }
  validates :result,  inclusion: { in: %w[accepted rejected] }
  validates :checkpoint,
            numericality: { only_integer: true, in: 1..3 },
            allow_nil: true
  validates :checkpoint, presence: true, if: -> { result == "accepted" }
  validates :reject_reason, presence: true, if: -> { result == "rejected" }
  validates :device, presence: true, if: -> { channel == "browser" && result == "accepted" }
  validates :marked_by_teacher, presence: true, if: -> { channel == "teacher" }
  validates :response_delay_ms,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true
end