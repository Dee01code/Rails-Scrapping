class Asin < ApplicationRecord
  has_many :asin_pincode_metrics, dependent: :destroy

  validates :asin, presence: true, uniqueness: true

  # Scopes
  scope :with_metrics, -> { joins(:asin_pincode_metrics).distinct }
  scope :prime_eligible, -> { joins(:asin_pincode_metrics).where(asin_pincode_metrics: { is_prime: true }).distinct }
end
