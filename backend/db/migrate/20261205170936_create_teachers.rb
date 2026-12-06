class CreateTeachers < ActiveRecord::Migration[8.1]
  def change
    create_table :teachers do |t|
      t.string :full_name, null: false
      t.string :login, null: false
      t.string :password_digest, null: false

      t.timestamps
    end
    add_index :teachers, :login, unique: true
  end
end
