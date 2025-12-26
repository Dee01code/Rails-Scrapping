module Exporters
  class SellerRollupCsv
    HEADERS = [
      :seller,
      :asin_count,
      :brands_count,
      :ratings_weighted_avg,
      :reviews_total,
      :content_quality_avg,
      :prime_coverage_avg,
      :median_price_inr,
      :avg_promise_days
    ]

    def self.call(rows)
      CsvExporter.call(
        rows,
        headers: HEADERS,
        file_name: "seller_rollup.csv"
      )
    end
  end
end
