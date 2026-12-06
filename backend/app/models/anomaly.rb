class Anomaly < ApplicationRecord
  belongs_to :lesson
  belongs_to :student, optional: true
  belongs_to :attendance_mark, optional: true, foreign_key: :mark_id
  validates :kind, presence: true
  validate :details_must_be_hash
  private
  def details_must_be_hash
    unless details.is_a?(Hash)
      errors.add(:details, "должен быть JSON-объектом")
    end
  end
end
