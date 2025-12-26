# app/jobs/scrape_asin_job.rb
class ScrapeAsinJob < ApplicationJob
  queue_as :default

  def perform(asin_id)
    Rails.logger.info "ScrapeAsinJob called for asin_id=#{asin_id}"
  end
end
