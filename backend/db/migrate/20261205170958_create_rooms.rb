class CreateRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :rooms do |t|
      t.string :name, null: false
      t.jsonb :allowed_networks, null: false, default: []

      t.timestamps
    end
    add_index :rooms, :name, unique: true
  end
end
