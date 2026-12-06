require "openssl"
require "base64"

namespace :demo do
  desc "Сквозная проверка бэкенда без фронта (после себя всё убирает)"
  task smoke: :environment do
    setting = ClockSetting.find_or_create_by!(id: Clock::SETTING_ID)
    lesson = Lesson.order(:starts_at).detect { |l| CheckpointWindowCalculator.new(l).windows.any? }
    abort "Нет занятия с окнами контрольных точек" unless lesson

    students = lesson.group.students.order(:id).to_a
    student = students.find { |s| !s.devices.exists? }
    other = (students - [student]).first
    abort "Нужны два студента группы, один из них без устройства" unless student && other

    device = nil
    begin
      # Ставим время внутрь первого окна контрольной точки
      window = CheckpointWindowCalculator.new(lesson).windows.first
      setting.update!(offset_seconds: ((window[:starts_at] + 30.seconds) - Time.current).to_i)

      key = OpenSSL::PKey::EC.generate("prime256v1")
      device = student.devices.create!(
        public_key: Base64.strict_encode64(key.public_to_der),
        status: "active", bound_at: Clock.now
      )

      sign = lambda do |k, token, device_id, time|
        der = k.sign("SHA256", [token, device_id, time].join("|"))
        r, s = OpenSSL::ASN1.decode(der).value.map { |i| i.value.to_s(2).rjust(32, "\x00".b) }
        Base64.strict_encode64(r + s)
      end

      attempt = lambda do |who, token, signer = key|
        time = (Clock.now.to_f * 1000).to_i.to_s
        AttendanceVerifier.new(
          student: who, device_id: device.id, token: token, client_time: time,
          signature: sign.call(signer, token, device.id, time),
          ip: "127.0.0.1", network_override: true
        ).call
      end

      check = lambda do |label, outcome, status, reason = nil|
        ok = outcome.status == status && (reason.nil? || outcome.reason == reason)
        puts "#{ok ? 'OK  ' : 'FAIL'} #{label}: #{outcome.status} #{outcome.reason}"
      end

      token = QrTokenService.generate(lesson, at: Clock.now)
      bad_token = token[0..-2] + (token[-1] == "A" ? "B" : "A")
      old_token = QrTokenService.generate(lesson, at: Clock.now - 30)

      check.call("честная отметка", attempt.call(student, token), :accepted)
      check.call("повторная отметка", attempt.call(student, token), :already_accepted)
      check.call("подделанный токен", attempt.call(student, bad_token), :rejected, "bad_signature")
      check.call("просроченный токен", attempt.call(student, old_token), :rejected, "expired")
      check.call("чужое устройство (за друга)", attempt.call(other, token), :rejected, "device_mismatch")
      check.call("чужая подпись устройства",
                 attempt.call(student, token, OpenSSL::PKey::EC.generate("prime256v1")),
                 :rejected, "bad_device_signature")
    ensure
      ids = [student.id, other.id]
      Anomaly.where(lesson_id: lesson.id, student_id: ids).delete_all
      AttendanceMark.where(lesson_id: lesson.id, student_id: ids).delete_all
      device&.destroy
      setting.update!(offset_seconds: 0)
    end
  end
end
