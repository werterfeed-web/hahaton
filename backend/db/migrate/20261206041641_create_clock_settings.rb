class CreateClockSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :clock_settings do |t|
      t.integer :offset_seconds, default: 0, null: false

      t.timestamps
    end
  end
end
