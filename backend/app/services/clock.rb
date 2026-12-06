#DEMO_MODE=true bin/rails server
class Clock
  SETTING_ID = 1

  def self.now
    Time.current + setting.offset_seconds.seconds
  end

  def self.advance(minutes)
    raise "Clock can be changed only in demo mode" unless demo_mode?
    setting.with_lock do
      setting.update!(
        offset_seconds: setting.offset_seconds + minutes.to_i * 60
      )
    end
  end

  def self.reset
    raise "Clock can be changed only in demo mode" unless demo_mode?
    setting.update!(offset_seconds: 0)
  end

  def self.demo_mode?
    ENV["DEMO_MODE"] == "true"
  end

  def self.setting
    ClockSetting.find_or_create_by!(id: SETTING_ID)
  end

  private_class_method :setting
end