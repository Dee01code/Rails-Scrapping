class CreatePincodes < ActiveRecord::Migration[8.0]
  def change
    create_table :pincodes do |t|
      t.string :city
      t.string :pincode

      t.timestamps
    end
  end
end
