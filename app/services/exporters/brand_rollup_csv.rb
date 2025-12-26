module Exporters
  class BrandRollupCsv
    HEADERS = [
      :brand,
      :asin_count,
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
        file_name: "brand_rollup.csv"
      )
    end
  end
end
