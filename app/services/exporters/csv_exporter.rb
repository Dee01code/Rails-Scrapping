# app/services/exporters/csv_exporter.rb
require "csv"

module Exporters
  class CsvExporter
    def self.call(rows, headers:, file_name:)
      new(rows, headers, file_name).call
    end

    def initialize(rows, headers, file_name)
      @rows = rows
      @headers = headers
      @file_name = file_name
    end

    def call
      CSV.open(file_path, "w", write_headers: true, headers: @headers) do |csv|
        @rows.each do |row|
          csv << @headers.map { |h| row[h] }
        end
      end

      file_path
    end

    private

    def file_path
      Rails.root.join("tmp", @file_name)
    end
  end
end
