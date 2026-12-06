require "test_helper"

class QrTokenServiceTest < ActiveSupport::TestCase
  setup do
    @group = Group.create!(
      name: "QR-TEST-GROUP"
    )

    @teacher = Teacher.create!(
      full_name: "Тестовый преподаватель",
      login: "qr_test_teacher",
      password: "password123"
    )

    @room = Room.create!(
      name: "QR-TEST-ROOM",
      allowed_networks: []
    )

    @lesson = Lesson.create!(
      group: @group,
      teacher: @teacher,
      room: @room,
      subject: "Тестовое занятие",
      starts_at: Time.zone.parse("2026-12-06 11:00:00"),
      ends_at: Time.zone.parse("2026-12-06 13:00:00"),
      secret: "test_lesson_secret_123456789"
    )

    @time = Time.zone.parse("2026-12-06 12:00:00")
  end

  test "generates token with three parts" do
    token = QrTokenService.generate(
      @lesson,
      at: @time
    )

    parts = token.split(":")

    assert_equal 3, parts.length
    assert_equal @lesson.id.to_s, parts[0]
    assert_equal (@time.to_i / 10).to_s, parts[1]
    assert_equal 22, parts[2].length
  end

 test "valid token is accepted" do
  calculator = CheckpointWindowCalculator.new(@lesson)

  checkpoint_window = calculator.windows.first

  assert_not_nil checkpoint_window

  interval_start = (
    (checkpoint_window[:starts_at].to_f / 10).ceil * 10
  ).to_i

  at = Time.zone.at(interval_start + 1)

  token = QrTokenService.generate(
    @lesson,
    at: at
  )

  result = QrTokenService.verify(
    token,
    at: at
  )

  assert_equal true, result[:valid]
  assert_equal @lesson.id, result[:lesson].id
  assert_equal checkpoint_window[:checkpoint], result[:checkpoint]
  assert_equal at.to_i / 10, result[:qr_window]
end

  test "tampered token is rejected" do
    token = QrTokenService.generate(
      @lesson,
      at: @time
    )

    parts = token.split(":")
    parts[2] = "A" + parts[2][1..]

    result = QrTokenService.verify(
      parts.join(":"),
      at: @time
    )

    assert_equal false, result[:valid]
    assert_equal "bad_signature", result[:reason]
  end

  test "old token is rejected" do
    token = QrTokenService.generate(
      @lesson,
      at: @time
    )

    result = QrTokenService.verify(
      token,
      at: @time + 13.seconds
    )

    assert_equal false, result[:valid]
    assert_equal "expired", result[:reason]
  end

  test "token from another lesson is rejected" do
    another_lesson = Lesson.create!(
      group: @group,
      teacher: @teacher,
      room: @room,
      subject: "Другое занятие",
      starts_at: @lesson.starts_at,
      ends_at: @lesson.ends_at,
      secret: "another_lesson_secret_123456"
    )

    token = QrTokenService.generate(
      @lesson,
      at: @time
    )

    parts = token.split(":")
    parts[0] = another_lesson.id.to_s

    result = QrTokenService.verify(
      parts.join(":"),
      at: @time
    )

    assert_equal false, result[:valid]
    assert_equal "bad_signature", result[:reason]
  end

  test "token from previous interval is accepted within tolerance" do
  calculator = CheckpointWindowCalculator.new(@lesson)

  checkpoint_window = calculator.windows.first

  assert_not_nil checkpoint_window

  interval_start = (
    (checkpoint_window[:starts_at].to_f / 10).ceil * 10
  ).to_i

  assert_operator(
    interval_start + 10,
    :<=,
    checkpoint_window[:ends_at].to_f
  )

  issued_at = Time.zone.at(interval_start + 9)

  token = QrTokenService.generate(
    @lesson,
    at: issued_at
  )

  verification_time = Time.zone.at(interval_start + 11.5)

  result = QrTokenService.verify(
    token,
    at: verification_time
  )

  assert_equal true, result[:valid]
end

  test "token from previous interval is rejected after tolerance" do
    issued_at = Time.zone.at(
      (@time.to_i / 10) * 10 + 9
    )

    token = QrTokenService.generate(
      @lesson,
      at: issued_at
    )

    result = QrTokenService.verify(
      token,
      at: issued_at + 3.1.seconds
    )

    assert_equal false, result[:valid]
    assert_equal "expired", result[:reason]
  end

  test "token outside lesson time is rejected" do
    token = QrTokenService.generate(
      @lesson,
      at: Time.zone.parse("2026-12-06 10:59:50")
    )

    result = QrTokenService.verify(
      token,
      at: Time.zone.parse("2026-12-06 10:59:50")
    )

    assert_equal false, result[:valid]
    assert_equal "lesson_not_active", result[:reason]
  end

  test "malformed token is rejected" do
    result = QrTokenService.verify(
      "not-a-valid-token",
      at: @time
    )

    assert_equal false, result[:valid]
    assert_equal "bad_format", result[:reason]
  end
end
