class Lesson < ApplicationRecord
  belongs_to :room
  belongs_to :teacher
  belongs_to :group
  has_secure_token :secret
  has_many :attendance_marks, dependent: :restrict_with_error
  has_many :anomalies, dependent: :restrict_with_error
  validates :subject, :starts_at, :ends_at, presence: true
  validate :ends_at_after_starts_at
  private
  def ends_at_after_starts_at
    return if starts_at.blank? || ends_at.blank?

    if ends_at <= starts_at
      errors.add(:ends_at, "должно быть позже начала занятия")
    end
  end
end
