ActiveAdmin.register Pincode do
  permit_params :city, :pincode

  menu priority: 4, label: "🗺️ Pincodes"

  # Optimize queries - prevent N+1
  controller do
    def scoped_collection
      super.includes(:asin_pincode_metrics)
    end
  end

  # Filters
  filter :city
  filter :pincode
  filter :created_at

  # Index View
  index do
    selectable_column
    id_column
    column :city
    column :pincode
    column "ASINs Scraped" do |pincode|
      pincode.asin_pincode_metrics.count
    end
    column "Prime Available" do |pincode|
      count = pincode.asin_pincode_metrics.where(is_prime: true).count
      label_text = count > 0 ? "Available" : "None"
      css_class = count > 0 ? "ok" : "warning"
      span "#{count} ASINs "
      span label_text, class: "status_tag #{css_class}"
    end
    column :created_at
    actions
  end

  # Show View
  show do
    attributes_table do
      row :id
      row :city
      row :pincode
      row "Total Metrics" do |pincode|
        pincode.asin_pincode_metrics.count
      end
      row :created_at
      row :updated_at
    end

    panel "Metrics for #{pincode.city}" do
      if pincode.asin_pincode_metrics.any?
        table_for pincode.asin_pincode_metrics.includes(:asin).limit(20) do
          column "ASIN" do |metric|
            link_to metric.asin.asin, admin_asin_path(metric.asin)
          end
          column "Brand" do |metric|
            metric.asin.brand
          end
          column "Price" do |metric|
            metric.price_inr ? "₹#{number_with_delimiter(metric.price_inr)}" : "—"
          end
          column "Prime" do |metric|
            status_tag(metric.is_prime ? "Yes" : "No", metric.is_prime ? :ok : nil)
          end
          column "Promise" do |metric|
            metric.promise_days ? "#{metric.promise_days} days" : "—"
          end
        end
        
        if pincode.asin_pincode_metrics.count > 20
          para "Showing first 20 of #{pincode.asin_pincode_metrics.count} metrics"
        end
      else
        para "No metrics for this pincode yet."
      end
    end

    active_admin_comments
  end

  # Form
  form do |f|
    f.inputs "Pincode Details" do
      f.input :city, hint: "Metro city name (e.g., Delhi, Mumbai)"
      f.input :pincode, hint: "6-digit pincode"
    end
    f.actions
  end

  # Collection action to seed metros
  collection_action :seed_metros, method: :post do
    metros = [
      { city: "Delhi", pincode: "110001" },
      { city: "Mumbai", pincode: "400001" },
      { city: "Bengaluru", pincode: "560001" },
      { city: "Chennai", pincode: "600001" },
      { city: "Kolkata", pincode: "700001" }
    ]

    created = 0
    skipped = 0

    metros.each do |metro|
      if Pincode.exists?(pincode: metro[:pincode])
        skipped += 1
      else
        Pincode.create!(metro)
        created += 1
      end
    end

    message = "Seeded #{created} metro pincodes"
    message += ", #{skipped} already existed" if skipped > 0

    redirect_to admin_pincodes_path, notice: message
  end

  # Action item on index
  action_item :seed_metros, only: :index do
    link_to "Seed 5 Metro Pincodes", seed_metros_admin_pincodes_path, method: :post,
            data: { confirm: "Add Delhi, Mumbai, Bengaluru, Chennai, Kolkata pincodes?" }
  end
end
