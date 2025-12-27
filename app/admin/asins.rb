ActiveAdmin.register Asin do
  permit_params :asin, :brand, :category, :title, :rating_avg, :rating_count_lifetime, 
                :content_quality_score, :conv_proxy, :title_length, :bullets_count, 
                :images_count, :has_video, :has_a_plus, :qna_count, :seller_name

  # Optimize queries - prevent N+1
  controller do
    def scoped_collection
      super.includes(:asin_pincode_metrics)
    end
  end

  # Filters
  filter :asin
  filter :brand
  filter :category
  filter :rating_avg
  filter :content_quality_score
  filter :has_video
  filter :has_a_plus
  filter :created_at

  # Action Items
  action_item :scrape_all, only: :index, priority: 0 do
    link_to "🚀 Scrape All ASINs", 
            bulk_scrape_admin_asins_path, 
            method: :post,
            data: { confirm: "This will scrape all #{Asin.count} ASINs. Continue?" },
            style: "background: #ef4444; color: white; font-weight: bold; padding: 10px 20px; border-radius: 6px; text-decoration: none; box-shadow: 0 2px 4px rgba(239, 68, 68, 0.4);"
  end

  action_item :import_file, only: :index, priority: 1 do
    raw <<-HTML
      <a href="#" onclick="triggerFileUpload(); return false;" style="background: #3b82f6; color: white; font-weight: bold; padding: 10px 20px; border-radius: 6px; text-decoration: none; box-shadow: 0 2px 4px rgba(59, 130, 246, 0.4);">
        📥 Import ASIN File
      </a>
      <form id="asin-import-form" action="#{bulk_import_admin_asins_path}" method="post" enctype="multipart/form-data" style="display:none;">
        <input type="hidden" name="authenticity_token" value="#{form_authenticity_token}">
        <input type="file" id="asin-file-input" name="file" accept=".txt,.csv" onchange="this.form.submit();">
      </form>
      <script>
        function triggerFileUpload() {
          document.getElementById('asin-file-input').click();
        }
      </script>
    HTML
  end

  action_item :scrape, only: :show, priority: 0 do
    link_to "🚀 Scrape Now", 
            scrape_admin_asin_path(resource), 
            method: :post,
            data: { confirm: "Scrape #{resource.asin} across all 5 pincodes?" },
            style: "background: #ef4444; color: white; font-weight: bold; padding: 10px 20px; border-radius: 6px; text-decoration: none; box-shadow: 0 2px 4px rgba(239, 68, 68, 0.4);"
  end

  # Index View
  index do
    selectable_column
    id_column
    column :asin do |asin|
      link_to asin.asin, admin_asin_path(asin)
    end
    column :brand
    column :rating_avg do |asin|
      if asin.rating_avg
        "⭐ #{asin.rating_avg} (#{asin.rating_count_lifetime} reviews)"
      else
        span "Not scraped", class: "status_tag warning"
      end
    end
    column "Metrics" do |asin|
      count = asin.asin_pincode_metrics.count
      label_text = count >= 5 ? "Complete" : (count > 0 ? "Partial" : "None")
      css_class = count >= 5 ? "ok" : (count > 0 ? "warning" : "error")
      span "#{count}/5 "
      span label_text, class: "status_tag #{css_class}"
    end
    column "Quality" do |asin|
      score = asin.content_quality_score || 0
      label_text = score > 70 ? "High" : (score > 40 ? "Medium" : "Low")
      css_class = score > 70 ? "ok" : (score > 40 ? "warning" : "error")
      span "#{score}/100 "
      span label_text, class: "status_tag #{css_class}"
    end
    column "Prime" do |asin|
      prime_count = asin.asin_pincode_metrics.where(is_prime: true).count
      if prime_count > 0
        "✓ #{prime_count}/5 metros"
      else
        "—"
      end
    end
    column :updated_at
    
    actions defaults: true do |asin|
      link_to "🚀 Scrape", scrape_admin_asin_path(asin), 
              method: :post, 
              data: { confirm: "Start scraping #{asin.asin}?" },
              style: "background: #ef4444; color: white; padding: 6px 12px; border-radius: 4px; text-decoration: none; font-weight: bold;"
    end
  end

  # Show View
  show do
    attributes_table do
      row :id
      row :asin
      row :brand
      row :category
      row :title
      row :seller_name
      
      row "Rating" do |asin|
        if asin.rating_avg
          "⭐ #{asin.rating_avg} (#{number_with_delimiter(asin.rating_count_lifetime)} reviews)"
        else
          span "Not available", class: "status_tag warning"
        end
      end
      
      row "Content Quality Score" do |asin|
        score = asin.content_quality_score || 0
        label_text = score > 70 ? "High" : (score > 40 ? "Medium" : "Low")
        css_class = score > 70 ? "ok" : (score > 40 ? "warning" : "error")
        span "#{score}/100 "
        span label_text, class: "status_tag #{css_class}"
      end
      
      row "Conversion Proxy" do |asin|
        asin.conv_proxy&.round(2)
      end
      
      row :created_at
      row :updated_at
    end

    panel "Content Quality Details" do
      attributes_table_for asin do
        row :title_length
        row :bullets_count
        row :images_count
        row "Has Video" do |a|
          css_class = a.has_video ? "yes" : "no"
          span(a.has_video ? "Yes" : "No", class: "status_tag #{css_class}")
        end
        row "Has A+ Content" do |a|
          css_class = a.has_a_plus ? "yes" : "no"
          span(a.has_a_plus ? "Yes" : "No", class: "status_tag #{css_class}")
        end
        row :qna_count
      end
    end

    panel "Metrics by Pincode (#{asin.asin_pincode_metrics.count})" do
      if asin.asin_pincode_metrics.any?
        table_for asin.asin_pincode_metrics.includes(:pincode) do
          column "City" do |metric|
            metric.pincode.city
          end
          column "Pincode" do |metric|
            metric.pincode.pincode
          end
          column "Price" do |metric|
            metric.price_inr ? "₹#{number_with_delimiter(metric.price_inr)}" : "—"
          end
          column "Discount" do |metric|
            metric.discount_pct ? "#{metric.discount_pct}%" : "—"
          end
          column "Prime" do |metric|
            label_text = metric.is_prime ? "Yes" : "No"
            css_class = metric.is_prime ? "ok" : "warning"
            span label_text, class: "status_tag #{css_class}"
          end
          column "Promise" do |metric|
            metric.promise_days ? "#{metric.promise_days} days" : "—"
          end
          column "Seller" do |metric|
            metric.buy_box_seller_name
          end
          column :updated_at
        end
      else
        para "No metrics yet. Click 'Scrape This ASIN' to fetch data."
      end
    end

    panel "Actions" do
      div style: "padding: 10px;" do
        link_to "🚀 Scrape This ASIN", scrape_admin_asin_path(asin), 
                method: :post, 
                data: { confirm: "Start scraping #{asin.asin} across all pincodes?" },
                class: "button"
        
        text_node " "
        
        link_to "📊 View on Amazon.in", "https://www.amazon.in/dp/#{asin.asin}", 
                target: "_blank", 
                class: "button"
      end
    end

    active_admin_comments
  end

  # Form
  form do |f|
    f.inputs "ASIN Details" do
      f.input :asin, hint: "10-character Amazon Standard Identification Number (e.g., B0DCTN4VC8)"
      f.input :brand
      f.input :category
      f.input :title, input_html: { rows: 3 }
    end
    
    f.actions
  end

  # Collection Actions
  collection_action :bulk_scrape, method: :post do
    count = Asin.count
    
    if count.zero?
      redirect_to admin_asins_path, alert: "No ASINs to scrape. Add some first!"
      return
    end

    Asin.find_each do |asin|
      ScrapeAsinJob.perform_later(asin.id)
    end
    
    redirect_to admin_asins_path, 
                notice: "Started scraping #{count} ASINs. Check back in a few minutes!"
  end

  collection_action :bulk_import, method: :post do
    unless params[:file]
      redirect_to admin_dashboard_path, alert: "No file provided"
      return
    end

    file = params[:file]
    content = file.read
    asins = content.split(/[\n,]/).map(&:strip).reject(&:empty?).uniq

    created = 0
    skipped = 0

    asins.each do |asin_code|
      if Asin.exists?(asin: asin_code)
        skipped += 1
      else
        Asin.create!(asin: asin_code)
        created += 1
      end
    end

    message = "Imported #{created} ASINs"
    message += ", skipped #{skipped} duplicates" if skipped > 0

    redirect_to admin_asins_path, notice: message
  rescue StandardError => e
    redirect_to admin_dashboard_path, alert: "Import failed: #{e.message}"
  end

  # Member Actions
  member_action :scrape, method: :post do
    ScrapeAsinJob.perform_later(resource.id)
    redirect_to admin_asin_path(resource), 
                notice: "Started scraping #{resource.asin}. Refresh in a minute to see results."
  end

  # Batch Actions
  batch_action :scrape do |ids|
    Asin.where(id: ids).find_each do |asin|
      ScrapeAsinJob.perform_later(asin.id)
    end
    
    redirect_to admin_asins_path, 
                notice: "Started scraping #{ids.size} ASINs"
  end

  batch_action :destroy, false # Disable default destroy
  
  batch_action :delete do |ids|
    Asin.where(id: ids).destroy_all
    redirect_to admin_asins_path, 
                notice: "Deleted #{ids.size} ASINs and their metrics"
  end
end
