require "openssl"
require "base64"

class QrTokenService
  QR_INTERVAL = AttendanceConfig::QR_TTL.to_i
  QR_TOLERANCE = AttendanceConfig::QR_TOLERANCE.to_i
  SIGNATURE_BYTES = 16

  TOKEN_FORMAT = /\A(\d+):(\d+):([A-Za-z0-9_-]{22})\z/

  def self.generate(lesson, at: Clock.now)
    window_number = at.to_i / QR_INTERVAL
    signature = generate_signature(lesson, window_number)

    "#{lesson.id}:#{window_number}:#{signature}"
  end

  def self.verify(token, at: Clock.now)
    parsed = parse_token(token)
    return failure("bad_format") unless parsed

    lesson_id, window_number, signature = parsed

    lesson = Lesson.find_by(id: lesson_id)
    return failure("bad_format") unless lesson

    expected_signature = generate_signature(lesson, window_number)
    unless secure_signature_match?(expected_signature, signature)
      return failure("bad_signature")
    end

    unless fresh_token?(window_number, at)
      return failure("expired", lesson: lesson, qr_window: window_number)
    end

    unless lesson_active?(lesson, at)
      return failure("lesson_not_active", lesson: lesson, qr_window: window_number)
    end

    interval_started_at = Time.zone.at(window_number * QR_INTERVAL)
    interval_ended_at = interval_started_at + QR_INTERVAL

    active_window = CheckpointWindowCalculator.new(lesson).windows.find do |window|
      interval_started_at < window[:ends_at] &&
        interval_ended_at > window[:starts_at]
    end

    unless active_window
      return failure("no_active_checkpoint", lesson: lesson, qr_window: window_number)
    end

    {
      valid: true,
      lesson: lesson,
      checkpoint: active_window[:checkpoint],
      qr_window: window_number
    }
  end

  class << self
    private

    def generate_signature(lesson, window_number)
      digest = OpenSSL::HMAC.digest(
        "SHA256", lesson.secret, "#{lesson.id}:#{window_number}"
      )
      Base64.urlsafe_encode64(digest.byteslice(0, SIGNATURE_BYTES), padding: false)
    end

    def parse_token(token)
      return nil unless token.is_a?(String)

      match = TOKEN_FORMAT.match(token)
      return nil unless match

      lesson_id = Integer(match[1], 10)
      window_number = Integer(match[2], 10)

      return nil unless lesson_id.positive?
      return nil if window_number.negative?

      [lesson_id, window_number, match[3]]
    rescue ArgumentError
      nil
    end

    def secure_signature_match?(expected, actual)
      return false unless expected.bytesize == actual.bytesize

      ActiveSupport::SecurityUtils.secure_compare(expected, actual)
    end

    def fresh_token?(window_number, at)
      current_window = at.to_i / QR_INTERVAL
      return true if window_number == current_window
      return false unless window_number == current_window - 1

      seconds_after_end = at.to_f - (window_number + 1) * QR_INTERVAL
      seconds_after_end >= 0 && seconds_after_end <= QR_TOLERANCE
    end

    def lesson_active?(lesson, at)
      at >= lesson.starts_at && at < lesson.ends_at
    end

    def failure(reason, lesson: nil, qr_window: nil)
      { valid: false, reason: reason, lesson: lesson, qr_window: qr_window }
    end
  end
end