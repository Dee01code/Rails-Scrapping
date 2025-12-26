module Analytics
  class SellerRollupAggregator
    def self.call(asin_summaries)
      new(asin_summaries).call
    end

    def initialize(asin_summaries)
      @asin_summaries = asin_summaries.compact
    end

    def call
      grouped_by_seller.map do |seller, rows|
        {
          seller: seller,
          asin_count: rows.size,
          brands_count: rows.map { |r| r[:brand] }.uniq.size,
          ratings_weighted_avg: weighted_rating_avg(rows),
          reviews_total: total_reviews(rows),
          content_quality_avg: avg(rows, :content_quality_score),
          prime_coverage_avg: avg(rows, :prime_coverage_pct),
          median_price_inr: median(rows.map { |r| r[:price_inr_median] }),
          avg_promise_days: avg(rows, :median_promise_days)
        }
      end
    end

    private

    # ---------- GROUPING ----------

    def grouped_by_seller
      @asin_summaries.group_by { |r| r[:buy_box_seller_name] }
    end

    # ---------- METRICS ----------

    def weighted_rating_avg(rows)
      total_weight = rows.sum { |r| r[:rating_count_lifetime].to_i }
      return nil if total_weight.zero?

      weighted_sum = rows.sum do |r|
        r[:rating_avg].to_f * r[:rating_count_lifetime].to_i
      end

      (weighted_sum / total_weight).round(2)
    end

    def total_reviews(rows)
      rows.sum { |r| r[:rating_count_lifetime].to_i }
    end

    def avg(rows, key)
      values = rows.map { |r| r[key] }.compact
      return nil if values.empty?

      (values.sum.to_f / values.size).round(2)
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
