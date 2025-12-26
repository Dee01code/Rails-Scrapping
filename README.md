# ASIN Metrics - Quick Start Guide

## Overview

This Rails application scrapes Amazon.in product pages to collect metrics for ASINs across 5 Indian metro pincodes, then aggregates the data at ASIN, Brand, and Seller levels.

## Setup

### 1. Install Dependencies

```bash
bundle install
rails db:migrate
```

### 2. Seed Metro Pincodes

```bash
rails db:seed
```
Admin User:
- admin@example.com
- Pass@123

This creates Pincode records for:
- Delhi: 110001
- Mumbai: 400001
- Bengaluru: 560001
- Chennai: 600001
- Kolkata: 700001

And 2 ASIN:
- 'B0FQG1LPVF'
- 'B0B4RZ3XNP'

### 3. Login with Admin User




# ASIN Metrics Implementation - Complete Summary



## ✅ What's Been Implemented

### 1. Database Schema
- **asins** table with all required fields:
  - Catalog: `asin`, `brand`, `category`, `title`
  - Ratings: `rating_avg`, `rating_count_lifetime`
  - Content: `title_length`, `bullets_count`, `images_count`, `has_video`, `has_a_plus`, `qna_count`
  - Computed: `content_quality_score`, `conv_proxy`

- **pincodes** table:
  - `city`, `pincode` (for 5 metros)

- **asin_pincode_metrics** table:
  - Availability: `is_prime`, `promise_text`, `promise_days`, `fulfillment_type`
  - Pricing: `price_inr`, `mrp_inr`, `discount_pct`
  - Seller: `buy_box_seller_name`

### 2. Scraping Layer (app/services/scrapers/)

#### Fetcher
- ✅ Fetches Amazon.in product pages
- ✅ Sets `deliveryPostalCode` cookie for pincode-specific data
- ✅ Handles retries and timeouts
- ✅ Realistic headers to avoid blocks

#### Parser  
- ✅ Extracts all required fields from HTML:
  - Catalog: brand, title, category
  - Ratings: rating_avg, rating_count_lifetime
  - Content: title_length, bullets, images, video, A+, Q&A
  - Pricing: price, MRP, discount
  - Delivery: promise text/days, Prime, fulfillment type
  - Seller: buy_box_seller_name
- ✅ Defensive parsing (missing fields don't crash)
- ✅ Date parsing for delivery promises

#### Persister
- ✅ Upserts ASIN master records
- ✅ Upserts ASIN × Pincode metrics
- ✅ Calculates Content Quality Score (0-100)
- ✅ Calculates Conversion Proxy
- ✅ Fully transactional and idempotent

#### Orchestrator (AmazonProductScraper)
- ✅ Coordinates scraping across all 5 pincodes
- ✅ Isolates failures (one pincode failure doesn't affect others)
- ✅ Comprehensive logging

### 3. Analytics Layer (app/services/analytics/)

#### AsinSummaryAggregator
- ✅ Aggregates metrics across 5 pincodes per ASIN
- ✅ Computes: median price/discount, Prime coverage %, min/median/max promise days
- ✅ Includes rating and quality metrics

#### BrandRollupAggregator
- ✅ Groups ASINs by brand
- ✅ Weighted average ratings
- ✅ Total reviews, average quality, Prime coverage
- ✅ Median pricing and average promise days

#### SellerRollupAggregator
- ✅ Groups ASINs by Buy Box seller
- ✅ Counts ASINs and brands per seller
- ✅ Same metrics as Brand rollup

### 4. Export Layer (app/services/exporters/)

#### CSV Exporters
- ✅ `AsinPincodeMetricsCsv` - Raw ASIN × Pincode data
- ✅ `AsinSummaryCsv` - ASIN-level aggregations
- ✅ `BrandRollupCsv` - Brand-level rollups
- ✅ `SellerRollupCsv` - Seller-level rollups
- ✅ All exports to `tmp/` directory

### 5. Background Jobs
- ✅ `ScrapeAsinJob` - Async scraping with error handling

### 7. Utilities
- ✅ `WarningsLogger` - Track scraping failures
- ✅ Test script (`script/test_pipeline.rb`)
- ✅ Model validations and scopes

### 8. Documentation
- ✅ `QUICKSTART.md` - Complete usage guide
- ✅ `SAMPLE_ASINS.md` - How to find and use ASINs
- ✅ `README.md` - Architecture overview (existing)

## 📊 Computed Metrics

### Content Quality Score (0-100)
```
- Title length (0-20): Ideal 80-200 chars
- Bullets count (0-20): Ideal ≥5
- Images count (0-20): Ideal ≥6
- Has video (+15)
- Has A+ content (+15)
- Q&A count (0-10): 10+ gets full 10
```

### Conversion Proxy
```
rating_avg × log₁₀(rating_count_lifetime + 10)
```

### Metro Coverage
```
% of 5 pincodes where is_prime = true
```