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

ActiveRecord::Schema[8.0].define(version: 2025_12_26_215540) do
  create_table "active_admin_comments", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "namespace"
    t.text "body"
    t.string "resource_type"
    t.bigint "resource_id"
    t.string "author_type"
    t.bigint "author_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource"
  end

  create_table "admin_users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
  end

  create_table "asin_pincode_metrics", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "asin_id", null: false
    t.bigint "pincode_id", null: false
    t.boolean "is_prime"
    t.string "promise_text"
    t.integer "promise_days"
    t.string "fulfillment_type"
    t.string "buy_box_seller_name"
    t.decimal "price_inr", precision: 10
    t.decimal "mrp_inr", precision: 10
    t.decimal "discount_pct", precision: 10
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["asin_id", "pincode_id"], name: "index_asin_pincode_metrics_on_asin_id_and_pincode_id", unique: true
    t.index ["asin_id"], name: "index_asin_pincode_metrics_on_asin_id"
    t.index ["pincode_id"], name: "index_asin_pincode_metrics_on_pincode_id"
  end

  create_table "asins", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "asin"
    t.string "brand"
    t.string "category"
    t.text "title"
    t.float "rating_avg"
    t.integer "rating_count_lifetime"
    t.integer "content_quality_score"
    t.float "conv_proxy"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "title_length"
    t.integer "bullets_count"
    t.integer "images_count"
    t.boolean "has_video"
    t.boolean "has_a_plus"
    t.integer "qna_count"
    t.string "seller_name"
    t.index ["asin"], name: "index_asins_on_asin", unique: true
  end

  create_table "pincodes", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "city"
    t.string "pincode"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pincode"], name: "index_pincodes_on_pincode", unique: true
  end

  add_foreign_key "asin_pincode_metrics", "asins"
  add_foreign_key "asin_pincode_metrics", "pincodes"
end
