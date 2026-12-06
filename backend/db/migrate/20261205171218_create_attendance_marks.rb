class CreateAttendanceMarks < ActiveRecord::Migration[8.1]
  def change
    create_table :attendance_marks do |t|
      t.references :lesson, null: false, foreign_key: true
      t.references :student, null: false, foreign_key: true
      t.references :device, null: true, foreign_key: true
      t.references :marked_by_teacher,
                    null: true,
                    foreign_key: { to_table: :teachers }
      t.integer :checkpoint, null: false
      t.string :channel, null: false
      t.string :result, null: false
      t.string :reject_reason
      t.string :client_ip
      t.boolean :network_ok
      t.integer :response_delay_ms
      t.datetime :created_at, null: false
    end

    add_index :attendance_marks,
              [:lesson_id, :student_id, :checkpoint],
              unique: true,
              where: "result = 'accepted'",
              name: "index_accepted_marks_unique_per_checkpoint"
  end
end
