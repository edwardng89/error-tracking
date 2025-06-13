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

ActiveRecord::Schema.define(version: 2025_06_12_001700) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "communication_records", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.text "body"
    t.integer "communication_recordable_id"
    t.string "communication_recordable_type"
    t.string "from"
    t.datetime "received_at"
    t.datetime "sent_at"
    t.string "subject"
    t.string "to"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "email_templates", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.boolean "active", default: true
    t.text "content"
    t.text "description"
    t.string "from_email"
    t.string "name"
    t.integer "sort_order"
    t.string "subject"
    t.string "template_type"
    t.string "token"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "froala_assets", force: :cascade do |t|
    t.string "file", null: false
    t.string "file_name"
    t.string "content_type"
    t.integer "file_size"
    t.string "type", limit: 30
    t.integer "width"
    t.integer "height"
    t.boolean "gallery"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["gallery"], name: "ix_froala_assets_on_gallery"
    t.index ["type"], name: "ix_froala_assets_on_type"
  end

  create_table "help_texts", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.boolean "active", default: true
    t.text "content"
    t.integer "help_text_id"
    t.string "name"
    t.text "token"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["help_text_id"], name: "ix_help_texts_on_help_text_id"
  end

  create_table "mosaico_images", id: :serial, force: :cascade do |t|
    t.string "file", null: false
    t.integer "width", null: false
    t.integer "height", null: false
    t.integer "filesize", null: false
    t.string "mime_type", null: false
    t.string "type", null: false
    t.integer "parent_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "mosaico_projects", id: :serial, force: :cascade do |t|
    t.text "html"
    t.text "content"
    t.text "metadata"
    t.string "template_name"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.bigint "email_template_id"
    t.index ["email_template_id"], name: "ix_mosaico_projects_on_email_template_id"
  end

  create_table "projects", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.boolean "active", default: true
    t.string "name"
    t.string "sidekiq_status"
    t.string "status_url"
    t.string "watchdog_token"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "application_hash"
    t.string "sidekiq_hash"
    t.string "server_status"
    t.datetime "issue_email_last_sent_at"
    t.integer "total_timeout"
    t.integer "connect_timeout"
    t.integer "consecutive_failures", default: 0
  end

  create_table "settings", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.string "email_footer"
    t.string "email_header"
    t.text "email_signature"
    t.integer "email_template_id"
    t.string "sender_address"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["email_template_id"], name: "ix_settings_on_email_template_id"
  end

  create_table "users", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.string "first_name"
    t.string "last_name"
    t.string "role"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "invitation_token"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.datetime "invitation_accepted_at"
    t.integer "invitation_limit"
    t.string "invited_by_type"
    t.bigint "invited_by_id"
    t.integer "invitations_count", default: 0
    t.integer "sign_in_count"
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.index ["email"], name: "ix_users_on_email", unique: true
    t.index ["invitation_token"], name: "ix_users_on_invitation_token", unique: true
    t.index ["invited_by_id"], name: "ix_users_on_invited_by_id"
    t.index ["invited_by_type", "invited_by_id"], name: "index_users_on_invited_by"
    t.index ["reset_password_token"], name: "ix_users_on_reset_password_token", unique: true
  end

  create_table "worker_logs", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.string "application_git"
    t.string "arguments"
    t.string "last_run"
    t.text "message"
    t.string "next_run"
    t.string "overall_project_status"
    t.integer "project_id"
    t.string "server_status"
    t.string "sidekiq_git"
    t.string "sidekiq_status"
    t.string "worker_name"
    t.string "worker_status"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["project_id"], name: "ix_worker_logs_on_project_id"
  end

  create_table "workers", force: :cascade do |t|
    t.integer "creator_id"
    t.integer "updater_id"
    t.datetime "deleted_at"
    t.integer "project_id"
    t.string "arguments"
    t.datetime "last_run"
    t.string "name"
    t.datetime "next_run"
    t.string "status"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["project_id"], name: "ix_workers_on_project_id"
  end

end
