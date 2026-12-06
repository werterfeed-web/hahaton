class Student < ApplicationRecord
  belongs_to :group
  has_secure_password
  has_many :auth_sessions, as: :user, dependent: :destroy
  has_many :devices, dependent: :restrict_with_error
  has_many :attendance_marks, dependent: :restrict_with_error
  has_many :anomalies, dependent: :nullify
  has_many :access_events, dependent: :restrict_with_error
  validates :code, presence: true, uniqueness: true
  validates :full_name, presence: true
  validates :login, presence: true, uniqueness: true
end