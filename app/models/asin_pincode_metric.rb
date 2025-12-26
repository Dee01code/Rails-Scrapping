class AsinPincodeMetric < ApplicationRecord
  belongs_to :asin
  belongs_to :pincode

  validates :asin_id, uniqueness: { scope: :pincode_id }

  # Scopes
  scope :prime, -> { where(is_prime: true) }
  scope :with_price, -> { where.not(price_inr: nil) }
  scope :with_promise, -> { where.not(promise_days: nil) }
end
