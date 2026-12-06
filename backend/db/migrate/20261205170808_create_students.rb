class CreateStudents < ActiveRecord::Migration[8.1]
  def change
    create_table :students do |t|
      t.string :code, null: false
      t.string :full_name, null: false
      t.references :group, null: false, foreign_key: true
      t.string :binding_code_digest
      t.datetime :binding_code_expires_at

      t.timestamps
    end

    add_index :students, :code, unique: true
  end
end
