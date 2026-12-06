class AccessEvent < ApplicationRecord
  belongs_to :student
  validates :happened_at, presence: true
  validates :direction, inclusion: { in: %w[in out] }
end
