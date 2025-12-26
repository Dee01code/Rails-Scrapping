module Analytics
  class AsinSummaryAggregator
    def self.call(asin)
      new(asin).call
    end

    def initialize(asin)
      @asin = asin
      @metrics = asin.asin_pincode_metrics
    end

    def call
      return {} if @metrics.empty?

      {
        asin: @asin.asin,
        brand: @asin.brand,
        category: @asin.category,
        buy_box_seller_name: mode(seller_names),
        price_inr_median: median(prices),
        discount_pct_median: median(discounts),
        prime_coverage_pct: prime_coverage,
        min_promise_days: promise_days.min,
        median_promise_days: median(promise_days),
        max_promise_days: promise_days.max,
        rating_avg: @asin.rating_avg,
        rating_count_lifetime: @asin.rating_count_lifetime,
        content_quality_score: @asin.content_quality_score,
        conv_proxy: @asin.conv_proxy
      }
    end

    private

    # ---------- FIELD EXTRACTORS ----------

    def prices
      @metrics.map(&:price_inr).compact
    end

    def discounts
      @metrics.map(&:discount_pct).compact
    end

    def promise_days
      @metrics.map(&:promise_days).compact
    end

    def seller_names
      @metrics.map(&:buy_box_seller_name).compact
    end

    # ---------- CALCULATIONS ----------

    def prime_coverage
      prime_count = @metrics.count { |m| m.is_prime }
      (prime_count.to_f / @metrics.size).round(2)
    end

    def mode(arr)
      arr.group_by(&:itself).transform_values(&:count).max_by { |_, v| v }&.first
    end

    def median(arr)
      return nil if arr.empty?

      sorted = arr.sort
      mid = sorted.length / 2

      sorted.length.odd? ?
        sorted[mid] :
        (sorted[mid - 1] + sorted[mid]) / 2.0
    end
  end
end
