class MakeCheckpointNullableInAttendanceMarks < ActiveRecord::Migration[8.1]
  def change
    change_column_null :attendance_marks, :checkpoint, true
  end
end
