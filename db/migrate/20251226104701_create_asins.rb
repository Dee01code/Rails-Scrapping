class CreateAsins < ActiveRecord::Migration[8.0]
  def change
    create_table :asins do |t|
      t.string :asin
      t.string :brand
      t.string :category
      t.text :title
      t.float :rating_avg
      t.integer :rating_count_lifetime
      t.integer :content_quality_score
      t.float :conv_proxy

      t.timestamps
    end
  end
end
