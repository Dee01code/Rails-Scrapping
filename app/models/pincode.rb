class Pincode < ApplicationRecord
  has_many :asin_pincode_metrics, dependent: :destroy

  validates :pincode, presence: true, uniqueness: true
  validates :city, presence: true
end
