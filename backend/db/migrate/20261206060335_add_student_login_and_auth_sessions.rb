class AddStudentLoginAndAuthSessions < ActiveRecord::Migration[8.1]
  def change
    add_column :students, :login, :string
    add_column :students, :password_digest, :string
    add_index  :students, :login, unique: true

    create_table :auth_sessions do |t|
      t.references :user, polymorphic: true, null: false
      t.string   :token_digest, null: false
      t.datetime :expires_at,   null: false
      t.timestamps
    end
    add_index :auth_sessions, :token_digest, unique: true

    add_index  :attendance_marks, [:lesson_id, :qr_window]
  end
end