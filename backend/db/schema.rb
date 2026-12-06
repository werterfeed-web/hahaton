# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_06_060335) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "access_events", force: :cascade do |t|
    t.bigint "student_id", null: false
    t.datetime "happened_at", null: false
    t.string "direction", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["student_id", "happened_at"], name: "index_access_events_on_student_id_and_happened_at"
    t.index ["student_id"], name: "index_access_events_on_student_id"
  end

  create_table "anomalies", force: :cascade do |t|
    t.string "kind", null: false
    t.bigint "lesson_id", null: false
    t.bigint "student_id"
    t.bigint "mark_id"
    t.jsonb "details", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["lesson_id"], name: "index_anomalies_on_lesson_id"
    t.index ["mark_id"], name: "index_anomalies_on_mark_id"
    t.index ["student_id"], name: "index_anomalies_on_student_id"
  end

  create_table "attendance_marks", force: :cascade do |t|
    t.bigint "lesson_id", null: false
    t.bigint "student_id", null: false
    t.bigint "device_id"
    t.bigint "marked_by_teacher_id"
    t.integer "checkpoint"
    t.string "channel", null: false
    t.string "result", null: false
    t.string "reject_reason"
    t.string "client_ip"
    t.boolean "network_ok"
    t.integer "response_delay_ms"
    t.datetime "created_at", null: false
    t.integer "qr_window"
    t.index ["device_id"], name: "index_attendance_marks_on_device_id"
    t.index ["lesson_id", "qr_window"], name: "index_attendance_marks_on_lesson_id_and_qr_window"
    t.index ["lesson_id", "student_id", "checkpoint"], name: "index_accepted_marks_unique_per_checkpoint", unique: true, where: "((result)::text = 'accepted'::text)"
    t.index ["lesson_id"], name: "index_attendance_marks_on_lesson_id"
    t.index ["marked_by_teacher_id"], name: "index_attendance_marks_on_marked_by_teacher_id"
    t.index ["student_id"], name: "index_attendance_marks_on_student_id"
  end

  create_table "auth_sessions", force: :cascade do |t|
    t.string "user_type", null: false
    t.bigint "user_id", null: false
    t.string "token_digest", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_auth_sessions_on_token_digest", unique: true
    t.index ["user_type", "user_id"], name: "index_auth_sessions_on_user"
  end

  create_table "clock_settings", force: :cascade do |t|
    t.integer "offset_seconds", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "devices", force: :cascade do |t|
    t.bigint "student_id", null: false
    t.text "public_key", null: false
    t.string "status", default: "active", null: false
    t.datetime "bound_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["public_key"], name: "index_devices_on_public_key", unique: true
    t.index ["student_id"], name: "index_devices_on_student_id"
    t.index ["student_id"], name: "index_devices_one_active_browser_per_student", unique: true, where: "((status)::text = 'active'::text)"
  end

  create_table "groups", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_groups_on_name", unique: true
  end

  create_table "lessons", force: :cascade do |t|
    t.bigint "room_id", null: false
    t.bigint "group_id", null: false
    t.bigint "teacher_id", null: false
    t.string "subject", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.string "secret", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id", "starts_at"], name: "index_lessons_on_group_id_and_starts_at"
    t.index ["group_id"], name: "index_lessons_on_group_id"
    t.index ["room_id"], name: "index_lessons_on_room_id"
    t.index ["teacher_id"], name: "index_lessons_on_teacher_id"
    t.check_constraint "ends_at > starts_at", name: "lessons_end_after_start"
  end

  create_table "rooms", force: :cascade do |t|
    t.string "name", null: false
    t.jsonb "allowed_networks", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_rooms_on_name", unique: true
  end

  create_table "students", force: :cascade do |t|
    t.string "code", null: false
    t.string "full_name", null: false
    t.bigint "group_id", null: false
    t.string "binding_code_digest"
    t.datetime "binding_code_expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "login"
    t.string "password_digest"
    t.index ["code"], name: "index_students_on_code", unique: true
    t.index ["group_id"], name: "index_students_on_group_id"
    t.index ["login"], name: "index_students_on_login", unique: true
  end

  create_table "teachers", force: :cascade do |t|
    t.string "full_name", null: false
    t.string "login", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["login"], name: "index_teachers_on_login", unique: true
  end

  add_foreign_key "access_events", "students"
  add_foreign_key "anomalies", "attendance_marks", column: "mark_id"
  add_foreign_key "anomalies", "lessons"
  add_foreign_key "anomalies", "students"
  add_foreign_key "attendance_marks", "devices"
  add_foreign_key "attendance_marks", "lessons"
  add_foreign_key "attendance_marks", "students"
  add_foreign_key "attendance_marks", "teachers", column: "marked_by_teacher_id"
  add_foreign_key "devices", "students"
  add_foreign_key "lessons", "groups"
  add_foreign_key "lessons", "rooms"
  add_foreign_key "lessons", "teachers"
  add_foreign_key "students", "groups"
end
