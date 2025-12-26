# frozen_string_literal: true
ActiveAdmin.register_page "Dashboard" do
  menu priority: 1, label: proc { I18n.t("active_admin.dashboard") }

  content title: proc { I18n.t("active_admin.dashboard") } do
    # Statistics Overview
    columns do
      column do
        panel "Data Statistics" do
          asins_count = Asin.count
          pincodes_count = Pincode.count
          metrics_count = AsinPincodeMetric.count
          expected_metrics = asins_count * pincodes_count
          coverage = expected_metrics > 0 ? (metrics_count.to_f / expected_metrics * 100).round(1) : 0

          div class: "attributes_table" do
            table do
              tbody do
                tr do
                  th "Total ASINs"
                  td asins_count
                end
                tr do
                  th "Metro Pincodes"
                  td pincodes_count
                end
                tr do
                  th "Scraped Metrics"
                  td "#{metrics_count} / #{expected_metrics}"
                end
                tr do
                  th "Coverage"
                  td do
                    if coverage > 80
                      span "#{coverage}% ", class: "status_tag ok"
                      span "Good", class: "status_tag ok"
                    else
                      span "#{coverage}% ", class: "status_tag warning"
                      span "Needs attention", class: "status_tag warning"
                    end
                  end
                end
              end
            end
          end
        end
      end

      column do
        panel "Quality Metrics" do
          if Asin.any?
            div class: "attributes_table" do
              table do
                tbody do
                  tr do
                    th "Avg Rating"
                    td Asin.average(:rating_avg)&.round(2) || "N/A"
                  end
                  tr do
                    th "Avg Reviews"
                    td Asin.average(:rating_count_lifetime)&.round(0) || "N/A"
                  end
                  tr do
                    th "Avg Content Quality"
                    td "#{Asin.average(:content_quality_score)&.round(0) || 0}/100"
                  end
                  tr do
                    th "ASINs with Video"
                    td Asin.where(has_video: true).count
                  end
                  tr do
                    th "ASINs with A+ Content"
                    td Asin.where(has_a_plus: true).count
                  end
                end
              end
            end
          else
            para "No ASIN data yet. Add ASINs and start scraping!"
          end
        end
      end

      column do
        panel "Price & Delivery" do
          if AsinPincodeMetric.any?
            div class: "attributes_table" do
              table do
                tbody do
                  tr do
                    th "Avg Price"
                    td "₹#{AsinPincodeMetric.average(:price_inr)&.round(2) || 'N/A'}"
                  end
                  tr do
                    th "Avg Discount"
                    td "#{AsinPincodeMetric.average(:discount_pct)&.round(1) || 0}%"
                  end
                  tr do
                    th "Prime ASINs"
                    td AsinPincodeMetric.where(is_prime: true).count
                  end
                  tr do
                    th "Avg Promise Days"
                    td "#{AsinPincodeMetric.average(:promise_days)&.round(1) || 'N/A'} days"
                  end
                end
              end
            end
          else
            para "No metrics data yet. Start scraping to see insights!"
          end
        end
      end
    end

    # Quick Actions
    columns do
      column do
        panel "Quick Actions" do
          div style: "padding: 10px;" do
            para style: "margin-bottom: 15px;" do
              link_to "➕ Add New ASIN", new_admin_asin_path, 
                      class: "button", style: "margin-right: 10px;"
              link_to "🗺️ Manage Pincodes", admin_pincodes_path, 
                      class: "button"
            end
            
            para style: "margin-bottom: 15px;" do
              link_to "🚀 Start Bulk Scraping", bulk_scrape_admin_asins_path, 
                      method: :post, 
                      data: { confirm: "Start scraping all ASINs? This may take several minutes." },
                      class: "button"
            end

            para style: "margin-bottom: 15px;" do
              strong "Import ASINs from file:"
              br
              form action: bulk_import_admin_asins_path, method: :post, 
                   enctype: "multipart/form-data", style: "margin-top: 10px;" do |f|
                input type: :hidden, name: :authenticity_token, value: form_authenticity_token
                input type: :file, name: :file, accept: ".txt,.csv"
                input type: :submit, value: "Import", class: "button"
              end
            end
          end
        end
      end

      column do
        panel "Export Reports" do
          div style: "padding: 10px;" do
            para "Download comprehensive CSV reports:"
            
            para style: "margin: 10px 0;" do
              link_to "📊 Go to Exports Page", 
                      admin_exports_path,
                      class: "button"
            end
            
            para style: "margin-top: 15px; font-size: 12px; color: #666;" do
              text_node "Available reports: ASIN × Pincode Metrics, ASIN Summary, Brand Rollup, Seller Rollup"
            end
          end
        end
      end

      column do
        panel "Recent Activity" do
          if Asin.any?
            table_for Asin.order(updated_at: :desc).limit(5) do
              column "ASIN" do |asin|
                link_to asin.asin, admin_asin_path(asin)
              end
              column "Brand", :brand
              column "Metrics" do |asin|
                "#{asin.asin_pincode_metrics.count}/5"
              end
              column "Quality" do |asin|
                score = asin.content_quality_score || 0
                label = score > 70 ? "High" : "Medium"
                css_class = score > 70 ? "ok" : "warning"
                span "#{score}/100 "
                span label, class: "status_tag #{css_class}"
              end
              column "Updated", :updated_at
            end
          else
            para "No ASINs yet. Add some to get started!"
          end
        end
      end
    end

    # Warnings
    warnings = WarningsLogger.read
    if warnings.any?
      panel "⚠️ Recent Warnings (#{warnings.size})" do
        div style: "max-height: 200px; overflow-y: auto; font-family: monospace; font-size: 12px;" do
          warnings.last(10).reverse_each do |warning|
            para warning.strip, style: "margin: 5px 0; color: #d97706;"
          end
        end
        
        para do
          link_to "View Full Log", admin_exports_warnings_path, class: "button"
        end
      end
    end
  end # content
end
