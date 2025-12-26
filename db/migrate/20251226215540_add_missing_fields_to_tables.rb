class AddMissingFieldsToTables < ActiveRecord::Migration[8.0]
  def change
    # Add content quality fields to asins
    add_column :asins, :title_length, :integer
    add_column :asins, :bullets_count, :integer
    add_column :asins, :images_count, :integer
    add_column :asins, :has_video, :boolean
    add_column :asins, :has_a_plus, :boolean
    add_column :asins, :qna_count, :integer
    add_column :asins, :seller_name, :string

    # Add index on asin for faster lookups
    add_index :asins, :asin, unique: true

    # Add index on pincode
    add_index :pincodes, :pincode, unique: true

    # Add composite index on asin_pincode_metrics
    add_index :asin_pincode_metrics, [:asin_id, :pincode_id], unique: true
  end
end
