# app/jobs/scrape_asin_job.rb
class ScrapeAsinJob < ApplicationJob
  queue_as :default

  def perform(asin_id)
    begin
      Rails.logger.info "ScrapeAsinJob called for asin_id=#{asin_id}"
      Scrapers::AmazonProductScraper.call(asin_id)
    rescue StandardError => e
      Rails.logger.error "ScrapeAsinJob failed for asin_id=#{asin_id} #{e.message}"
    end
  end
end
