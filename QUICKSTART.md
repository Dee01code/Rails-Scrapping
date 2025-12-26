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

