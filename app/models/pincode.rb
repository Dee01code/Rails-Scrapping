class Pincode < ApplicationRecord
  has_many :asin_pincode_metrics, dependent: :destroy
end
