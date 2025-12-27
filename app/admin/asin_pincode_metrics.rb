ActiveAdmin.register AsinPincodeMetric do
  menu priority: 5, label: "📊 Metrics"

  # Optimize queries - prevent N+1
  config.sort_order = 'updated_at_desc'
  
  scope :all, default: true
  
  controller do
    def scoped_collection
      super.includes(:asin, :pincode)
    end
  end

  # Filters
  filter :asin, collection: -> { Asin.order(:asin).pluck(:asin, :id) }
  filter :pincode, collection: -> { Pincode.order(:city).pluck(:city, :id) }
  filter :is_prime
  filter :price_inr
  filter :discount_pct
  filter :promise_days
  filter :buy_box_seller_name
  filter :created_at

  # Index View
  index do
    selectable_column
    id_column
    column "ASIN" do |metric|
      link_to metric.asin.asin, admin_asin_path(metric.asin)
    end
    column "Brand" do |metric|
      metric.asin.brand
    end
    column "City" do |metric|
      metric.pincode.city
    end
    column "Price" do |metric|
      if metric.price_inr
        div do
          strong "₹#{number_with_delimiter(metric.price_inr)}"
          if metric.discount_pct && metric.discount_pct > 0
            br
            span style: "color: green; font-size: 11px;" do
              "#{metric.discount_pct}% off"
            end
          end
        end
      else
        "—"
      end
    end
    column "Prime" do |metric|
      if metric.is_prime
        span "✓ Prime", class: "status_tag ok"
      else
        "—"
      end
    end
    column "Delivery" do |metric|
      if metric.promise_days
        "#{metric.promise_days} days"
      else
        "—"
      end
    end
    column "Seller" do |metric|
      truncate(metric.buy_box_seller_name, length: 30)
    end
    column :updated_at
    actions
  end

  # Show View
  show do
    attributes_table do
      row :id
      row "ASIN" do |metric|
        link_to metric.asin.asin, admin_asin_path(metric.asin)
      end
      row "Brand" do |metric|
        metric.asin.brand
      end
      row "Pincode" do |metric|
        "#{metric.pincode.city} - #{metric.pincode.pincode}"
      end
      
      row "Prime" do |metric|
        label_text = metric.is_prime ? "Available" : "Not Available"
        css_class = metric.is_prime ? "ok" : "warning"
        span label_text, class: "status_tag #{css_class}"
      end
      
      row :promise_text
      row "Promise Days" do |metric|
        metric.promise_days ? "#{metric.promise_days} days" : "Not available"
      end
      row :fulfillment_type
      
      row "Price" do |metric|
        metric.price_inr ? "₹#{number_with_delimiter(metric.price_inr)}" : "Not available"
      end
      row "MRP" do |metric|
        metric.mrp_inr ? "₹#{number_with_delimiter(metric.mrp_inr)}" : "Not available"
      end
      row "Discount" do |metric|
        if metric.discount_pct && metric.discount_pct > 0
          span "#{metric.discount_pct}% OFF "
          span "Active", class: "status_tag ok"
        else
          "No discount"
        end
      end
      
      row :buy_box_seller_name
      row :created_at
      row :updated_at
    end

    active_admin_comments
  end

  # CSV export configuration
  csv do
    column("ASIN") { |metric| metric.asin.asin }
    column("Brand") { |metric| metric.asin.brand }
    column("City") { |metric| metric.pincode.city }
    column("Pincode") { |metric| metric.pincode.pincode }
    column :price_inr
    column :mrp_inr
    column :discount_pct
    column :is_prime
    column :promise_text
    column :promise_days
    column :fulfillment_type
    column :buy_box_seller_name
    column :created_at
    column :updated_at
  end
end
