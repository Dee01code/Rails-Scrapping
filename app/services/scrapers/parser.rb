# app/services/scrapers/parser.rb
module Scrapers
  class Parser
    def self.call(html)
      new(html).call
    end

    def initialize(html)
      @doc = Nokogiri::HTML(html)
    end

    def call
      {
        rating_avg: rating_avg,
        rating_count: rating_count,
        price_inr: price_inr,
        mrp_inr: mrp_inr,
        discount_pct: discount_pct,
        buy_box_seller_name: buy_box_seller_name,
        is_prime: prime?,
        promise_days: promise_days,
        image_count: image_count,
        bullet_count: bullet_count,
        description_length: description_length
      }
    end

    private

    ## ---------- Ratings ----------

    def rating_avg
      text = @doc.at_css("span.a-icon-alt")&.text
      text&.split&.first&.to_f
    end

    def rating_count
      text = @doc.at_css("#acrCustomerReviewText")&.text
      text&.gsub(/[^\d]/, "")&.to_i
    end

    ## ---------- Pricing ----------

    def price_inr
      price_text = @doc.at_css("span.a-price span.a-offscreen")&.text
      extract_price(price_text)
    end

    def mrp_inr
      mrp_text = @doc.at_css("span.a-text-price span.a-offscreen")&.text
      extract_price(mrp_text)
    end

    def discount_pct
      return nil unless price_inr && mrp_inr && mrp_inr > 0

      (((mrp_inr - price_inr) / mrp_inr) * 100).round
    end

    ## ---------- Seller ----------

    def buy_box_seller_name
      @doc.at_css("#sellerProfileTriggerId")&.text&.strip
    end

    ## ---------- Prime & Delivery ----------

    def prime?
      @doc.css("i.a-icon-prime").any?
    end

    def promise_days
      text = @doc.at_css("#mir-layout-DELIVERY_BLOCK span")&.text
      extract_days(text)
    end

    ## ---------- Content Quality ----------

    def image_count
      @doc.css("#altImages img").count
    end

    def bullet_count
      @doc.css("#feature-bullets ul li").count
    end

    def description_length
      @doc.at_css("#productDescription")&.text&.length
    end

    ## ---------- Helpers ----------

    def extract_price(text)
      return nil unless text
      text.gsub(/[^\d\.]/, "").to_f
    end

    def extract_days(text)
      return nil unless text
      match = text.match(/(\d+)\s*day/i)
      match[1].to_i if match
    end
  end
end
