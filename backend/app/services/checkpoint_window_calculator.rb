class CheckpointWindowCalculator
  def initialize(lesson)
    @lesson = lesson
  end

  def windows
    return [] unless valid_lesson?

    zones = [
      first_zone,
      middle_zone,
      last_zone
    ]

    result = zones.each_with_index.map do |zone, index|
      calculate_window(zone, index + 1)
    end

    return [] if result.any?(&:nil?)

    return [] unless result.each_cons(2).all? do |first, second|
      first[:ends_at] <= second[:starts_at]
    end

    result
  end

  def active_checkpoint(at: Clock.now)
    return nil if at < @lesson.starts_at || at >= @lesson.ends_at

    active_window = windows.find do |window|
      at >= window[:starts_at] && at < window[:ends_at]
    end

    active_window&.fetch(:checkpoint)
  end

  private

  def valid_lesson?
    @lesson.starts_at.present? &&
      @lesson.ends_at.present? &&
      @lesson.secret.present? &&
      @lesson.ends_at > @lesson.starts_at
  end

  def first_zone
    [
      @lesson.starts_at,
      @lesson.starts_at + AttendanceConfig::FIRST_ZONE_DURATION
    ]
  end

  def middle_zone
    middle = @lesson.starts_at +
             (@lesson.ends_at - @lesson.starts_at) / 2

    [
      middle - AttendanceConfig::MIDDLE_ZONE_RADIUS,
      middle + AttendanceConfig::MIDDLE_ZONE_RADIUS
    ]
  end

  def last_zone
    [
      @lesson.ends_at - AttendanceConfig::LAST_ZONE_DURATION,
      @lesson.ends_at
    ]
  end

  def calculate_window(zone, checkpoint)
    zone_start, zone_end = zone

    window_duration = AttendanceConfig::WINDOW_DURATION
    available_seconds = (zone_end - zone_start).to_i -
                        window_duration.to_i

    return nil if available_seconds < 0

    digest = OpenSSL::HMAC.hexdigest(
      "SHA256",
      @lesson.secret,
      "#{@lesson.id}:#{checkpoint}"
    )

    offset = digest.to_i(16) % (available_seconds + 1)

    starts_at = zone_start + offset.seconds

    {
      checkpoint: checkpoint,
      starts_at: starts_at,
      ends_at: starts_at + window_duration
    }
  end
end