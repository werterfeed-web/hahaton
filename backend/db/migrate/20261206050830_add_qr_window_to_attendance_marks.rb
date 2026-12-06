class AddQrWindowToAttendanceMarks < ActiveRecord::Migration[8.1]
  def change
    add_column :attendance_marks, :qr_window, :integer
  end
end