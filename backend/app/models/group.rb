class Group < ApplicationRecord
    has_many :students, dependent: :restrict_with_error
    has_many :lessons, dependent: :restrict_with_error
    validates :name, presence: true, uniqueness: true
end
