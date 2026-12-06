require "test_helper"

class CheckpointWindowCalculatorTest < ActiveSupport::TestCase
  setup do
    @lesson = lessons(:one)
    @calculator = CheckpointWindowCalculator.new(@lesson)
  end

  test "создаёт три окна в правильном порядке" do
    windows = @calculator.windows

    assert_equal 3, windows.size

    assert_operator windows[0][:ends_at], :<=, windows[1][:starts_at]
    assert_operator windows[1][:ends_at], :<=, windows[2][:starts_at]
  end

  test "окна остаются неизменными" do
    first = @calculator.windows
    second = @calculator.windows

    assert_equal first, second
  end

  test "до и после занятия нет активной точки" do
    assert_nil @calculator.active_checkpoint(
      at: @lesson.starts_at - 1.minute
    )

    assert_nil @calculator.active_checkpoint(
      at: @lesson.ends_at + 1.minute
    )
  end

  test "между окнами нет активной точки" do
    windows = @calculator.windows
    gap_time = windows[0][:ends_at] + 1.second

    assert_nil @calculator.active_checkpoint(at: gap_time)
  end
end