class CreateAsinPincodeMetrics < ActiveRecord::Migration[8.0]
  def change
    create_table :asin_pincode_metrics do |t|
      t.references :asin, null: false, foreign_key: true
      t.references :pincode, null: false, foreign_key: true
      t.boolean :is_prime
      t.string :promise_text
      t.integer :promise_days
      t.string :fulfillment_type
      t.string :buy_box_seller_name
      t.decimal :price_inr
      t.decimal :mrp_inr
      t.decimal :discount_pct

      t.timestamps
    end
  end
end
