# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

AdminUser.create!(email: 'admin@example.com', password: 'Pass@123', password_confirmation: 'Pass@123') if Rails.env.development?

Asin.find_or_create_by!(asin: 'B0FQG1LPVF')
Asin.find_or_create_by!(asin: 'B0B4RZ3XNP')

metros = [
  { city: "Delhi", pincode: "110001" },
  { city: "Mumbai", pincode: "400001" },
  { city: "Bengaluru", pincode: "560001" },
  { city: "Chennai", pincode: "600001" },
  { city: "Kolkata", pincode: "700001" }
]

metros.each do |metro|
  Pincode.find_or_create_by!(pincode: metro[:pincode]) do |p|
    p.city = metro[:city]
  end
  puts "✓ Seeded #{metro[:city]} - #{metro[:pincode]}"
end

puts "\n✓ All #{Pincode.count} pincodes seeded"