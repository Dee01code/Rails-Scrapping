# app/services/warnings_logger.rb
class WarningsLogger
  LOG_FILE = Rails.root.join("tmp", "warnings.log")

  def self.log(message)
    File.open(LOG_FILE, "a") do |f|
      f.puts "[#{Time.current}] #{message}"
    end
  end

  def self.clear
    File.delete(LOG_FILE) if File.exist?(LOG_FILE)
  end

  def self.read
    return [] unless File.exist?(LOG_FILE)
    File.readlines(LOG_FILE)
  end

  # Log specific warning types
  def self.fetch_failed(asin:, pincode:, reason:)
    log("FETCH_FAILED | ASIN: #{asin} | Pincode: #{pincode} | Reason: #{reason}")
  end

  def self.parse_failed(asin:, pincode:, field:)
    log("PARSE_FAILED | ASIN: #{asin} | Pincode: #{pincode} | Missing: #{field}")
  end

  def self.persist_failed(asin:, pincode:, error:)
    log("PERSIST_FAILED | ASIN: #{asin} | Pincode: #{pincode} | Error: #{error}")
  end
end
