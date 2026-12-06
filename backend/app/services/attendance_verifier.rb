require "ipaddr"

class AttendanceVerifier
  Outcome = Struct.new(:status, :reason, :checkpoint, keyword_init: true)

  ENTRY_LOOKBACK = 90.minutes

  def initialize(student:, device_id:, token:, client_time:, signature:, ip:,
                 network_override: nil, at: Clock.now)
    @student = student
    @device_id = device_id
    @token = token.to_s
    @client_time = client_time.to_s
    @signature = signature.to_s
    @ip = ip.to_s
    @network_override = network_override 
    @at = at
  end

  def call
    qr = QrTokenService.verify(@token, at: @at)
    unless qr[:valid]
      return outcome(:rejected, qr[:reason]) unless qr[:lesson]
      return reject(qr[:lesson], nil, qr[:reason], window: qr[:qr_window])
    end

    lesson = qr[:lesson]
    checkpoint = qr[:checkpoint]
    window = qr[:qr_window]
    ctx = { checkpoint: checkpoint, window: window }

    if @student.group_id != lesson.group_id
      return reject(lesson, nil, "wrong_group", **ctx,
                    anomaly: ["wrong_group", { student_group: @student.group_id,
                                               lesson_group: lesson.group_id }])
    end

    return reject(lesson, nil, "device_required", **ctx) if @device_id.blank?

    device = Device.find_by(id: @device_id)
    unless device && device.status == "active"
      return reject(lesson, nil, "unknown_device", **ctx)
    end

    if device.student_id != @student.id
      return reject(lesson, device, "device_mismatch", **ctx,
                    anomaly: ["device_student_mismatch",
                              { device_id: device.id, device_owner_id: device.student_id }])
    end

    message = [@token, device.id, @client_time].join("|")
    unless DeviceSignature.verify(device.public_key, message, @signature)
      return reject(lesson, device, "bad_device_signature", **ctx)
    end

    if already_accepted?(lesson, checkpoint)
      return outcome(:already_accepted, nil, checkpoint)
    end

    network_ok = network_ok?(lesson.room)
    anomalies = []
    anomalies << ["outside_network", { ip: @ip }] unless network_ok
    anomalies << ["no_building_entry", {}] unless entered_building?(lesson)

    ActiveRecord::Base.transaction do
      mark = AttendanceMark.create!(
        lesson: lesson, student: @student, device: device,
        checkpoint: checkpoint, channel: "browser", result: "accepted",
        client_ip: @ip, network_ok: network_ok, qr_window: window,
        created_at: @at
      )
      anomalies.each { |kind, details| record_anomaly(kind, lesson, mark, details) }
    end

    outcome(:accepted, nil, checkpoint)
  rescue ActiveRecord::RecordNotUnique
    outcome(:already_accepted, nil, checkpoint)
  end

  private

  def outcome(status, reason, checkpoint = nil)
    Outcome.new(status: status, reason: reason&.to_s, checkpoint: checkpoint)
  end

  def reject(lesson, device, reason, checkpoint: nil, window: nil, anomaly: nil)
    ActiveRecord::Base.transaction do
      mark = AttendanceMark.create!(
        lesson: lesson, student: @student, device: device,
        checkpoint: checkpoint, channel: "browser", result: "rejected",
        reject_reason: reason.to_s, client_ip: @ip, qr_window: window,
        created_at: @at
      )
      record_anomaly(anomaly[0], lesson, mark, anomaly[1]) if anomaly
    end
    outcome(:rejected, reason, checkpoint)
  end

  def record_anomaly(kind, lesson, mark, details)
    Anomaly.create!(kind: kind, lesson: lesson, student: @student,
                    attendance_mark: mark, details: details, created_at: @at)
  end

  def already_accepted?(lesson, checkpoint)
    AttendanceMark.exists?(lesson_id: lesson.id, student_id: @student.id,
                           checkpoint: checkpoint, result: "accepted")
  end

  def network_ok?(room)
    return @network_override unless @network_override.nil?

    addr = IPAddr.new(@ip)
    room.allowed_networks.any? { |net| IPAddr.new(net).include?(addr) }
  rescue IPAddr::Error
    false
  end

  def entered_building?(lesson)
    AccessEvent.where(student_id: @student.id, direction: "in",
                      happened_at: (lesson.starts_at - ENTRY_LOOKBACK)..@at).exists?
  end
end