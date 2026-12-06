class Device < ApplicationRecord
  belongs_to :student
  has_many :attendance_marks, dependent: :restrict_with_error

  validates :public_key, presence: true, uniqueness: true
  validates :status, inclusion: { in: %w[active revoked] }
  validates :bound_at, presence: true

end
