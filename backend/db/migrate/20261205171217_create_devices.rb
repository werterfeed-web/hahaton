class CreateDevices < ActiveRecord::Migration[8.1]
  def change
    create_table :devices do |t|
      t.references :student, null: false, foreign_key: true
      t.text :public_key, null: false
      t.string :status, null: false, default: "active"
      t.datetime :bound_at, null: false

      t.timestamps
    end

    add_index :devices, :public_key, unique: true

    add_index :devices, :student_id,
              unique: true,
              where: "status = 'active'",
              name: "index_devices_one_active_browser_per_student"
  end
end
