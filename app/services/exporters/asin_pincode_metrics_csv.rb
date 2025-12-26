module Exporters
  class AsinPincodeMetricsCsv
    HEADERS = [
      :asin,
      :pincode,
      :city,
      :is_prime,
      :promise_text,
      :promise_days,
      :fulfillment_type,
      :buy_box_seller_name,
      :price_inr,
      :mrp_inr,
      :discount_pct
    ]

    def self.call
      new.call
    end

    def call
      rows = build_rows
      
      CsvExporter.call(
        rows,
        headers: HEADERS,
        file_name: "asin_pincode_metrics.csv"
      )
    end

    private

    def build_rows
      AsinPincodeMetric.includes(:asin, :pincode).map do |metric|
        {
          asin: metric.asin.asin,
          pincode: metric.pincode.pincode,
          city: metric.pincode.city,
          is_prime: metric.is_prime,
          promise_text: metric.promise_text,
          promise_days: metric.promise_days,
          fulfillment_type: metric.fulfillment_type,
          buy_box_seller_name: metric.buy_box_seller_name,
          price_inr: metric.price_inr,
          mrp_inr: metric.mrp_inr,
          discount_pct: metric.discount_pct
        }
      end
    end
  end
end
