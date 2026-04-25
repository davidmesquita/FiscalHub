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

ActiveRecord::Schema[7.1].define(version: 2026_04_24_090300) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "companies", force: :cascade do |t|
    t.string "name", null: false
    t.string "legal_name", null: false
    t.string "cnpj", null: false
    t.string "slug", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cnpj"], name: "index_companies_on_cnpj", unique: true
    t.index ["slug"], name: "index_companies_on_slug", unique: true
  end

  create_table "invoices", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "created_by_id", null: false
    t.string "number", null: false
    t.string "issuer_name", null: false
    t.string "issuer_document", null: false
    t.decimal "total_amount", precision: 15, scale: 2, null: false
    t.decimal "risk_amount", precision: 15, scale: 2, default: "0.0", null: false
    t.string "cfop", null: false
    t.date "issued_on", null: false
    t.string "status", default: "pending", null: false
    t.string "access_key"
    t.text "xml_payload"
    t.jsonb "metadata", default: {}, null: false
    t.text "validation_message"
    t.datetime "validation_requested_at"
    t.datetime "validated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["access_key"], name: "index_invoices_on_access_key", unique: true
    t.index ["company_id", "number"], name: "index_invoices_on_company_id_and_number", unique: true
    t.index ["company_id"], name: "index_invoices_on_company_id"
    t.index ["created_by_id"], name: "index_invoices_on_created_by_id"
    t.index ["issued_on"], name: "index_invoices_on_issued_on"
    t.index ["status"], name: "index_invoices_on_status"
  end

  create_table "monthly_reports", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "requested_by_id", null: false
    t.date "reference_month", null: false
    t.string "status", default: "queued", null: false
    t.integer "total_invoices", default: 0, null: false
    t.integer "compliant_invoices", default: 0, null: false
    t.decimal "total_amount", precision: 15, scale: 2, default: "0.0", null: false
    t.decimal "risk_amount", precision: 15, scale: 2, default: "0.0", null: false
    t.string "report_file_path"
    t.datetime "generated_at"
    t.datetime "delivered_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "reference_month"], name: "index_monthly_reports_on_company_id_and_reference_month", unique: true
    t.index ["company_id"], name: "index_monthly_reports_on_company_id"
    t.index ["requested_by_id"], name: "index_monthly_reports_on_requested_by_id"
    t.index ["status"], name: "index_monthly_reports_on_status"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "name", null: false
    t.integer "role", default: 0, null: false
    t.string "jti", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_users_on_company_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["jti"], name: "index_users_on_jti", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "invoices", "companies"
  add_foreign_key "invoices", "users", column: "created_by_id"
  add_foreign_key "monthly_reports", "companies"
  add_foreign_key "monthly_reports", "users", column: "requested_by_id"
  add_foreign_key "users", "companies"
end
