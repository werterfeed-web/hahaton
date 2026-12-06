class ClockSetting < ApplicationRecord
    validates :offset_seconds, numericality: {
    only_integer: true
  }
end
