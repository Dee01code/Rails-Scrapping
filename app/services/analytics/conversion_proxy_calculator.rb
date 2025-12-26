# app/services/analytics/conversion_proxy_calculator.rb
module Analytics
  class ConversionProxyCalculator
    def self.call(input)
      new(input).call
    end

    # {
    #   rating_avg: Float | nil,
    #   rating_count: Integer | nil,
    #   pincodes: [
    #       {
    #       price_inr: Float | nil,
    #       is_prime: Boolean | nil,
    #       promise_days: Integer | nil
    #       }
    #   ]
    # }


    def initialize(input)
      @rating_avg = input[:rating_avg]
      @rating_count = input[:rating_count]
      @pincodes = input[:pincodes] || []
    end

    def call
      scores = @pincodes.map { |p| per_pincode_score(p) }.compact
      return 0.0 if scores.empty?

      median(scores).round(3)
    end

    private

    # -------- PER PINCODE --------

    def per_pincode_score(pincode)
      price = pincode[:price_inr]
      return nil unless price

      trust = trust_factor
      value = price_factor(price)
      speed = delivery_factor(pincode[:promise_days])
      prime = prime_factor(pincode[:is_prime])

      (trust * value * speed * prime).clamp(0.0, 1.0)
    end

    # -------- FACTORS --------

    def trust_factor
      return 0.7 unless @rating_avg

      base = (@rating_avg / 5.0) # 0.2 – 1.0
      confidence = Math.log10((@rating_count || 1) + 1) / 3.0

      (base + confidence).clamp(0.6, 1.1)
    end

    def price_factor(price)
      # Temporary heuristic until category medians exist
      case price
      when 0..500 then 1.1
      when 500..1500 then 1.0
      else 0.85
      end
    end

    def delivery_factor(days)
      return 0.85 unless days

      case days
      when 0..2 then 1.1
      when 3..5 then 1.0
      else 0.8
      end
    end

    def prime_factor(is_prime)
      is_prime ? 1.05 : 1.0
    end

    # -------- UTILS --------

    def median(arr)
      sorted = arr.sort
      mid = sorted.length / 2

      sorted.length.odd? ?
        sorted[mid] :
        (sorted[mid - 1] + sorted[mid]) / 2.0
    end
  end
end

