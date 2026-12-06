class CreateAnomalies < ActiveRecord::Migration[8.1]
  def change
    create_table :anomalies do |t|
      t.string :kind, null: false
      t.references :lesson, null: false, foreign_key: true
      t.references :student, null: true, foreign_key: true
      t.bigint :mark_id, null: true
      t.foreign_key :attendance_marks, column: :mark_id
      t.jsonb :details, null: false, default: {}
      t.datetime :created_at, null: false
    end
    add_index :anomalies, :mark_id
  end
end
