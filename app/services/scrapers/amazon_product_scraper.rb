# app/services/scrapers/amazon_product_scraper.rb
module Scrapers
  class AmazonProductScraper
    def self.call(asin_id)
      new(asin_id).call
    end

    def initialize(asin_id)
      @asin = Asin.find(asin_id)
    end

    def call
      Pincode.find_each do |pincode|
        scrape_for_pincode(pincode)
      end
    rescue StandardError => e
      Rails.logger.error(
        "[Orchestrator] Fatal error asin_id=#{@asin.id} #{e.message}"
      )
    end

    private

    def scrape_for_pincode(pincode)
      html = Scrapers::Fetcher.call(
        asin: @asin.asin,
        pincode: pincode.pincode
      )

      unless html
        Rails.logger.warn(
          "[Orchestrator] Fetch failed asin=#{@asin.asin} pincode=#{pincode.pincode}"
        )
        return
      end

      parsed = Scrapers::Parser.call(html)

      Scrapers::Persister.call(
        asin: @asin.asin,
        pincode: pincode.pincode,
        data: parsed
      )

      Rails.logger.info(
        "[Orchestrator] Success asin=#{@asin.asin} pincode=#{pincode.pincode}"
      )
    rescue StandardError => e
      Rails.logger.error(
        "[Orchestrator] Error asin=#{@asin.asin} pincode=#{pincode.pincode} #{e.message}"
      )
    end
  end
end
