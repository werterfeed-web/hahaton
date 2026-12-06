class CreateLessons < ActiveRecord::Migration[8.1]
  def change
    create_table :lessons do |t|
      t.references :room, null: false, foreign_key: true
      t.references :group, null: false, foreign_key: true
      t.references :teacher, null: false, foreign_key: true
      t.string :subject, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :secret, null: false

      t.timestamps
    end

    add_index :lessons, [:group_id, :starts_at]
    add_check_constraint :lessons,
      "ends_at > starts_at",
      name: "lessons_end_after_start"
  end
end
