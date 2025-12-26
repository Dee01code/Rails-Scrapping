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
        # Catalog fields
        brand: brand,
        title: title,
        category: category,

        # Quality & social proof
        rating_avg: rating_avg,
        rating_count_lifetime: rating_count,

        # Content quality primitives
        title_length: title_length,
        bullets_count: bullets_count,
        images_count: images_count,
        has_video: has_video?,
        has_a_plus: has_a_plus?,
        qna_count: qna_count,

        # Price & promo
        price_inr: price_inr,
        mrp_inr: mrp_inr,
        discount_pct: discount_pct,

        # Availability & speed
        buy_box_seller_name: buy_box_seller_name,
        is_prime: prime?,
        promise_text: promise_text,
        promise_days: promise_days,
        fulfillment_type: fulfillment_type
      }
    end

    private

    ## ---------- Catalog ----------

    def brand
      @doc.at_css("a#bylineInfo")&.text&.strip&.gsub(/^Visit the |^Brand: /, "")
    end

    def title
      @doc.at_css("#productTitle")&.text&.strip
    end

    def category
      breadcrumbs = @doc.css("#wayfinding-breadcrumbs_feature_div ul li")
      breadcrumbs.last&.text&.strip if breadcrumbs.any?
    end

    ## ---------- Ratings ----------

    def rating_avg
      text = @doc.at_css("span.a-icon-alt")&.text
      text&.split&.first&.to_f
    end

    def rating_count
      text = @doc.at_css("#acrCustomerReviewText")&.text
      text&.gsub(/[^\d]/, "")&.to_i
    end

    ## ---------- Content Quality ----------

    def title_length
      title&.length || 0
    end

    def bullets_count
      @doc.css("#feature-bullets ul li span.a-list-item").count
    end

    def images_count
      @doc.css("#altImages img").count
    end

    def has_video?
      @doc.css("div.videoBlock").any? || @doc.css("span.video-playing").any?
    end

    def has_a_plus?
      @doc.css("#aplus").any? || @doc.css("#aplus_feature_div").any?
    end

    def qna_count
      text = @doc.at_css("#askATFLink span")&.text
      match = text&.match(/(\d+)/)
      match ? match[1].to_i : 0
    end

    ## ---------- Pricing ----------

    def price_inr
      price_text = @doc.at_css("span.a-price span.a-offscreen")&.text ||
                   @doc.at_css(".a-price.reinventPricePriceToPayMargin span.a-offscreen")&.text
      extract_price(price_text)
    end

    def mrp_inr
      mrp_text = @doc.at_css("span.a-text-price span.a-offscreen")&.text ||
                 @doc.at_css(".a-price.a-text-price span.a-offscreen")&.text
      extract_price(mrp_text)
    end

    def discount_pct
      return nil unless price_inr && mrp_inr && mrp_inr > 0

      (((mrp_inr - price_inr) / mrp_inr) * 100).round(2)
    end

    ## ---------- Seller ----------

    def buy_box_seller_name
      @doc.at_css("#sellerProfileTriggerId")&.text&.strip ||
      @doc.at_css("#merchantInfoFeature_feature_div .offer-display-feature-text span")&.text&.strip
    end

    ## ---------- Prime & Delivery ----------

    def prime?
      @doc.css("i.a-icon-prime").any? || @doc.css("span#primePopoverContent").any?
    end

    def promise_text
      @doc.at_css("#mir-layout-DELIVERY_BLOCK span.a-text-bold")&.text&.strip ||
      @doc.at_css("#deliveryBlockMessage span")&.text&.strip
    end

    def promise_days
      text = promise_text
      return nil unless text

      extract_days(text)
    end

    def fulfillment_type
      seller_text = @doc.at_css("#tabular-buybox-truncate-0 span")&.text&.strip
      return "FBA" if seller_text&.include?("Fulfilled by Amazon")
      return "FBM" if buy_box_seller_name && !seller_text&.include?("Amazon")
      nil
    end

    ## ---------- Helpers ----------

    def extract_price(text)
      return nil unless text
      cleaned = text.gsub(/[^\d\.]/, "")
      cleaned.empty? ? nil : cleaned.to_f
    end

    def extract_days(text)
      return nil unless text

      # Try to extract number of days from various formats
      # "Get it by Tue, 24 Sep" - calculate from date
      # "Get it tomorrow" - 1 day
      # "Get it in 3 days" - 3 days

      return 1 if text.match?(/tomorrow/i)

      if match = text.match(/(\d+)\s*day/i)
        return match[1].to_i
      end

      # Try to parse date format
      if match = text.match(/(\d{1,2})\s+([A-Za-z]{3})/i)
        day = match[1].to_i
        month_abbr = match[2]

        begin
          # Simple approximation: assume current year
          date_str = "#{day} #{month_abbr} #{Date.today.year}"
          delivery_date = Date.parse(date_str)

          # If the date is in the past, assume it's next year
          delivery_date = delivery_date.next_year if delivery_date < Date.today

          return (delivery_date - Date.today).to_i
        rescue
          nil
        end
      end

      nil
    end
  end
end
