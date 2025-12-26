ActiveAdmin.register_page "Exports" do
  menu priority: 3, label: "📊 Exports"

  content title: "Export Reports" do
    panel "Generate and Download CSV Reports" do
      div style: "padding: 20px;" do
        columns do
          column do
            panel "📈 ASIN-Level Reports" do
              para "Export detailed metrics for each ASIN"
              
              div style: "margin: 20px 0; padding: 15px; background: #f9fafb; border-left: 4px solid #3b82f6;" do
                h4 "ASIN × Pincode Metrics", style: "margin: 0 0 10px 0;"
                para "Raw scraped data for each ASIN and pincode combination"
                para do
                  link_to "📥 Download CSV", 
                          admin_exports_export_asin_pincode_metrics_path(format: :csv),
                          class: "button",
                          style: "background: #3b82f6; color: white; padding: 8px 16px; text-decoration: none; border-radius: 4px; display: inline-block; margin-top: 10px;"
                end
              end

              div style: "margin: 20px 0; padding: 15px; background: #f9fafb; border-left: 4px solid #3b82f6;" do
                h4 "ASIN Summary", style: "margin: 0 0 10px 0;"
                para "Aggregated metrics per ASIN (across all 5 pincodes)"
                para do
                  link_to "📥 Download CSV", 
                          admin_exports_export_asin_summary_path(format: :csv),
                          class: "button",
                          style: "background: #3b82f6; color: white; padding: 8px 16px; text-decoration: none; border-radius: 4px; display: inline-block; margin-top: 10px;"
                end
              end
            end
          end

          column do
            panel "🏢 Aggregated Reports" do
              para "Export brand and seller analytics"
              
              div style: "margin: 20px 0; padding: 15px; background: #f9fafb; border-left: 4px solid #10b981;" do
                h4 "Brand Rollup", style: "margin: 0 0 10px 0;"
                para "Metrics grouped by brand with weighted averages"
                para do
                  link_to "📥 Download CSV", 
                          admin_exports_export_brand_rollup_path(format: :csv),
                          class: "button",
                          style: "background: #10b981; color: white; padding: 8px 16px; text-decoration: none; border-radius: 4px; display: inline-block; margin-top: 10px;"
                end
              end

              div style: "margin: 20px 0; padding: 15px; background: #f9fafb; border-left: 4px solid #10b981;" do
                h4 "Seller Rollup", style: "margin: 0 0 10px 0;"
                para "Metrics grouped by Buy Box seller"
                para do
                  link_to "📥 Download CSV", 
                          admin_exports_export_seller_rollup_path(format: :csv),
                          class: "button",
                          style: "background: #10b981; color: white; padding: 8px 16px; text-decoration: none; border-radius: 4px; display: inline-block; margin-top: 10px;"
                end
              end
            end
          end
        end

        panel "📋 Report Details" do
          div class: "attributes_table" do
            table do
              thead do
                tr do
                  th "Report"
                  th "Rows"
                  th "Description"
                end
              end
              tbody do
                tr do
                  td "ASIN × Pincode Metrics"
                  td AsinPincodeMetric.count
                  td "Raw data: ASIN, Pincode, Price, Discount, Prime, Delivery, Seller"
                end
                tr do
                  td "ASIN Summary"
                  td Asin.count
                  td "Aggregated: Median price, Prime coverage, Quality score, Ratings"
                end
                tr do
                  td "Brand Rollup"
                  td Asin.distinct.pluck(:brand).compact.size
                  td "Per brand: ASIN count, Weighted ratings, Avg quality, Coverage"
                end
                tr do
                  td "Seller Rollup"
                  td AsinPincodeMetric.distinct.pluck(:buy_box_seller_name).compact.size
                  td "Per seller: ASIN count, Brands count, Weighted ratings, Coverage"
                end
              end
            end
          end
        end

        begin
          warnings = WarningsLogger.read
          if warnings.any?
            panel "⚠️ Scraping Warnings (#{warnings.size})" do
              para "Issues encountered during scraping:"
              
              div style: "max-height: 300px; overflow-y: auto; font-family: monospace; font-size: 12px; background: #fef3c7; padding: 10px; border-radius: 5px;" do
                warnings.last(20).reverse_each do |warning|
                  para warning.strip, style: "margin: 5px 0; color: #92400e;"
                end
              end
              
              para style: "margin-top: 15px;" do
                link_to "Download Full Warnings Log", 
                        admin_exports_warnings_path,
                        class: "button"
              end
            end
          else
            panel "✅ No Warnings" do
              para "All scraping completed successfully!"
            end
          end
        rescue => e
          panel "⚠️ Warnings" do
            para "Unable to load warnings: #{e.message}"
          end
        end
      end
    end
  end

  # Collection actions for CSV generation
  page_action :export_asin_pincode_metrics, method: :get do
    metrics = AsinPincodeMetric.includes(:asin, :pincode).all
    
    respond_to do |format|
      format.csv do
        headers['Content-Disposition'] = "attachment; filename=\"asin_pincode_metrics_#{Date.today}.csv\""
        headers['Content-Type'] = 'text/csv'

        csv_data = CSV.generate do |csv|
          csv << ['ASIN', 'Pincode', 'City', 'Prime', 'Promise Text', 'Promise Days', 
                  'Fulfillment', 'Seller', 'Price (INR)', 'MRP (INR)', 'Discount %']
          
          metrics.each do |m|
            csv << [
              m.asin.asin,
              m.pincode.pincode,
              m.pincode.city,
              m.is_prime,
              m.promise_text,
              m.promise_days,
              m.fulfillment_type,
              m.buy_box_seller_name,
              m.price_inr,
              m.mrp_inr,
              m.discount_pct
            ]
          end
        end

        render plain: csv_data
      end
    end
  end

  page_action :export_asin_summary, method: :get do
    asin_summaries = Asin.includes(:asin_pincode_metrics).map do |asin|
      Analytics::AsinSummaryAggregator.call(asin)
    end

    respond_to do |format|
      format.csv do
        headers['Content-Disposition'] = "attachment; filename=\"asin_summary_#{Date.today}.csv\""
        headers['Content-Type'] = 'text/csv'

        csv_data = CSV.generate do |csv|
          csv << ['ASIN', 'Brand', 'Category', 'Seller', 'Price Median (INR)', 
                  'Discount Median %', 'Prime Coverage %', 'Min Promise Days', 
                  'Median Promise Days', 'Max Promise Days', 'Rating Avg', 
                  'Rating Count', 'Content Quality Score', 'Conv Proxy']
          
          asin_summaries.each do |s|
            csv << [
              s[:asin],
              s[:brand],
              s[:category],
              s[:buy_box_seller_name],
              s[:price_inr_median],
              s[:discount_pct_median],
              (s[:prime_coverage_pct] * 100).round(1),
              s[:min_promise_days],
              s[:median_promise_days],
              s[:max_promise_days],
              s[:rating_avg],
              s[:rating_count_lifetime],
              s[:content_quality_score],
              s[:conv_proxy]&.round(2)
            ]
          end
        end

        render plain: csv_data
      end
    end
  end

  page_action :export_brand_rollup, method: :get do
    asin_summaries = Asin.includes(:asin_pincode_metrics).map do |asin|
      Analytics::AsinSummaryAggregator.call(asin)
    end
    brand_rollup = Analytics::BrandRollupAggregator.call(asin_summaries)

    respond_to do |format|
      format.csv do
        headers['Content-Disposition'] = "attachment; filename=\"brand_rollup_#{Date.today}.csv\""
        headers['Content-Type'] = 'text/csv'

        csv_data = CSV.generate do |csv|
          csv << ['Brand', 'ASIN Count', 'Ratings Weighted Avg', 'Reviews Total',
                  'Content Quality Avg', 'Prime Coverage Avg %', 'Median Price (INR)', 
                  'Avg Promise Days']
          
          brand_rollup.each do |b|
            csv << [
              b[:brand],
              b[:asin_count],
              b[:ratings_weighted_avg],
              b[:reviews_total],
              b[:content_quality_avg],
              (b[:prime_coverage_avg] * 100).round(1),
              b[:median_price_inr],
              b[:avg_promise_days]
            ]
          end
        end

        render plain: csv_data
      end
    end
  end

  page_action :export_seller_rollup, method: :get do
    asin_summaries = Asin.includes(:asin_pincode_metrics).map do |asin|
      Analytics::AsinSummaryAggregator.call(asin)
    end
    seller_rollup = Analytics::SellerRollupAggregator.call(asin_summaries)

    respond_to do |format|
      format.csv do
        headers['Content-Disposition'] = "attachment; filename=\"seller_rollup_#{Date.today}.csv\""
        headers['Content-Type'] = 'text/csv'

        csv_data = CSV.generate do |csv|
          csv << ['Seller', 'ASIN Count', 'Brands Count', 'Ratings Weighted Avg', 
                  'Reviews Total', 'Content Quality Avg', 'Prime Coverage Avg %', 
                  'Median Price (INR)', 'Avg Promise Days']
          
          seller_rollup.each do |s|
            csv << [
              s[:seller],
              s[:asin_count],
              s[:brands_count],
              s[:ratings_weighted_avg],
              s[:reviews_total],
              s[:content_quality_avg],
              (s[:prime_coverage_avg] * 100).round(1),
              s[:median_price_inr],
              s[:avg_promise_days]
            ]
          end
        end

        render plain: csv_data
      end
    end
  end

  page_action :warnings, method: :get do
    warnings = WarningsLogger.read
    
    respond_to do |format|
      format.html do
        render plain: warnings.join("\n"), content_type: 'text/plain'
      end
    end
  end
end
