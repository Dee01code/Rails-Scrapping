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
        pincode_record = find_pincode
        upsert_metric(asin_record, pincode_record)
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
      asin_record = Asin.find_or_initialize_by(asin: @asin)
      
      # Update catalog and quality fields (pincode-independent)
      asin_record.assign_attributes(asin_attributes)
      
      # Calculate derived metrics
      asin_record.content_quality_score = calculate_content_quality_score
      asin_record.conv_proxy = calculate_conv_proxy
      
      asin_record.save!
      asin_record
    end

    def asin_attributes
      {
        brand: @data[:brand],
        title: @data[:title],
        category: @data[:category],
        rating_avg: @data[:rating_avg],
        rating_count_lifetime: @data[:rating_count_lifetime],
        title_length: @data[:title_length],
        bullets_count: @data[:bullets_count],
        images_count: @data[:images_count],
        has_video: @data[:has_video],
        has_a_plus: @data[:has_a_plus],
        qna_count: @data[:qna_count],
        seller_name: @data[:buy_box_seller_name]
      }
    end

    ## ---------- Pincode ----------

    def find_pincode
      Pincode.find_by!(pincode: @pincode)
    end

    ## ---------- Metrics ----------

    def upsert_metric(asin_record, pincode_record)
      metric = AsinPincodeMetric.find_or_initialize_by(
        asin: asin_record,
        pincode: pincode_record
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
        promise_text: @data[:promise_text],
        promise_days: @data[:promise_days],
        fulfillment_type: @data[:fulfillment_type],
        buy_box_seller_name: @data[:buy_box_seller_name]
      }
    end

    ## ---------- Calculations ----------

    def calculate_content_quality_score
      score = 0

      # Title length (0-20): ideal 80-200 chars
      title_len = @data[:title_length] || 0
      if title_len >= 80 && title_len <= 200
        score += 20
      elsif title_len > 0
        score += [20 * (title_len.to_f / 80), 20].min.to_i
      end

      # Bullets count (0-20): ideal >= 5
      bullets = @data[:bullets_count] || 0
      score += [bullets * 4, 20].min

      # Images count (0-20): ideal >= 6
      images = @data[:images_count] || 0
      score += [images * 3.33, 20].min.to_i

      # Video (+15)
      score += 15 if @data[:has_video]

      # A+ content (+15)
      score += 15 if @data[:has_a_plus]

      # Q&A count (0-10): 10+ gets full 10
      qna = @data[:qna_count] || 0
      score += [qna, 10].min

      [score, 100].min
    end

    def calculate_conv_proxy
      rating_avg = @data[:rating_avg]
      rating_count = @data[:rating_count_lifetime]

      return nil unless rating_avg && rating_count

      rating_avg * Math.log10(rating_count + 10)
    end
  end
end
