class Teacher < ApplicationRecord
  has_many :lessons, dependent: :restrict_with_error
  has_many :auth_sessions, as: :user, dependent: :destroy
  has_many :marked_attendance_marks,
           class_name: "AttendanceMark",
           foreign_key: :marked_by_teacher_id
  has_secure_password
  validates :full_name, presence: true
  validates :login, presence: true, uniqueness: true
end