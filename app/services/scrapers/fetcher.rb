module Scrapers
  class Fetcher
    BASE_URL = "https://www.amazon.in/dp".freeze

    DEFAULT_HEADERS = {
      "User-Agent" =>
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "\
        "AppleWebKit/537.36 (KHTML, like Gecko) "\
        "Chrome/120.0.0.0 Safari/537.36",
      "Accept-Language" => "en-IN,en;q=0.9",
      "Accept" => "text/html,application/xhtml+xml"
    }.freeze

    TIMEOUT_SECONDS = 10
    RETRY_COUNT = 2

    def self.call(asin:, pincode:)
      new(asin, pincode).call
    end

    def initialize(asin, pincode)
      @asin = asin
      @pincode = pincode
    end

    def call
      response = connection.get(product_url)

      return response.body if response.success?

      Rails.logger.warn(
        "[Fetcher] Non-200 response asin=#{@asin} pincode=#{@pincode} status=#{response.status}"
      )
      WarningsLogger.fetch_failed(asin: @asin, pincode: @pincode, reason: "HTTP #{response.status}")
      nil
    rescue Faraday::TimeoutError, Faraday::ConnectionFailed => e
      Rails.logger.error(
        "[Fetcher] Network error asin=#{@asin} pincode=#{@pincode} #{e.class}"
      )
      WarningsLogger.fetch_failed(asin: @asin, pincode: @pincode, reason: e.class.name)
      nil
    rescue StandardError => e
      Rails.logger.error(
        "[Fetcher] Unexpected error asin=#{@asin} pincode=#{@pincode} #{e.message}"
      )
      WarningsLogger.fetch_failed(asin: @asin, pincode: @pincode, reason: e.message)
      nil
    end

    private

    def product_url
      "#{BASE_URL}/#{@asin}"
    end

    def connection
      @connection ||= Faraday.new(headers: headers) do |conn|
        conn.options.timeout = TIMEOUT_SECONDS
        conn.options.open_timeout = TIMEOUT_SECONDS

        conn.request :retry,
          max: RETRY_COUNT,
          interval: 1,
          backoff_factor: 2,
          retry_statuses: [429, 500, 502, 503, 504]

        conn.adapter Faraday.default_adapter
      end
    end

    def headers
      DEFAULT_HEADERS.merge(
        "Cookie" => cookie_header
      )
    end

    def cookie_header
      "deliveryPostalCode=#{@pincode}; session-id=000-0000000-0000000"
    end
  end
end
