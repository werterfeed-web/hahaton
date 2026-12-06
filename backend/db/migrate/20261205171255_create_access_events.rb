class CreateAccessEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :access_events do |t|
      t.references :student, null: false, foreign_key: true
      t.datetime :happened_at, null: false
      t.string :direction, null: false

      t.timestamps
    end
    add_index :access_events, [:student_id, :happened_at]
  end
end
