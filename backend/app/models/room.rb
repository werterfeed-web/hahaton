class Room < ApplicationRecord
    has_many :lessons, dependent: :restrict_with_error
    validates :name, presence: true, uniqueness: true
    validate :allowed_networks_must_be_string_array
    private
    def allowed_networks_must_be_string_array
        unless allowed_networks.is_a?(Array) &&
            allowed_networks.all? { |network| network.is_a?(String) }
            errors.add(:allowed_networks, "должен быть массивом строк")
        end
    end
end
