module Exporters
  class AsinSummaryCsv
    HEADERS = [
      :asin,
      :brand,
      :category,
      :buy_box_seller_name,
      :price_inr_median,
      :discount_pct_median,
      :prime_coverage_pct,
      :min_promise_days,
      :median_promise_days,
      :max_promise_days,
      :rating_avg,
      :rating_count_lifetime,
      :content_quality_score,
      :conv_proxy
    ]

    def self.call(rows)
      CsvExporter.call(
        rows,
        headers: HEADERS,
        file_name: "asin_summary.csv"
      )
    end
  end
end
