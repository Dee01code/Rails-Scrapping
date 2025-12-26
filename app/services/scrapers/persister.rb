# app/services/scrapers/persister.rb
module Scrapers
  class Persister
    def self.call(asin:, pincode:, data:)
      new(asin, pincode, data).call
    end

    def initialize(asin, pincode, data)
      @asin = asin
      @pincode = pincode
      @data = data
    end

    def call
      ActiveRecord::Base.transaction do
        asin_record = upsert_asin
        upsert_metric(asin_record)
      end
    rescue StandardError => e
      Rails.logger.error(
        "[Persister] Failed asin=#{@asin} pincode=#{@pincode} #{e.message}"
      )
      nil
    end

    private

    ## ---------- ASIN ----------

    def upsert_asin
      Asin.find_or_create_by!(asin: @asin) do |record|
        record.brand = @data[:buy_box_seller_name]
        record.rating_avg = @data[:rating_avg]
        record.rating_count_lifetime = @data[:rating_count]
      end
    end

    ## ---------- Metrics ----------

    def upsert_metric(asin_record)
      pincode = Pincode.find_by!(pincode: @pincode)

      metric = AsinPincodeMetric.find_or_initialize_by(
        asin: asin_record,
        pincode: pincode
      )

      metric.assign_attributes(metric_attributes)

      metric.save!
      metric
    end

    def metric_attributes
      {
        price_inr: @data[:price_inr],
        mrp_inr: @data[:mrp_inr],
        discount_pct: @data[:discount_pct],
        is_prime: @data[:is_prime],
        promise_days: @data[:promise_days],
        buy_box_seller_name: @data[:buy_box_seller_name]
      }
      # image_count: @data[:image_count],
      # bullet_count: @data[:bullet_count],
      # description_length: @data[:description_length]
    end
  end
end
