# Acme Corp

## Overview

- **Industry:** Consumer products (kitchen widgets and accessories)
- **Market:** United States, nationwide
- **Website:** acmecorp.example.com
- **Primary objective:** Drive online purchases via Shopify store
- **Monthly ad budget:** $12,000–$15,000 across platforms
- **Engagement start:** January 2026

## Platforms

- **Meta Ads:** Active. Prospecting + retargeting. Account ID: `act_1234567890`
- **Google Ads:** Active. Search + Shopping. Customer ID: `123-456-7890`
- **LinkedIn Ads:** Not active for this client (B2C product, not relevant)

## KPI targets

| Metric | Target | Notes |
|--------|--------|-------|
| CPA (purchase) | Under $50 | Blended across platforms |
| ROAS | Above 3.0x | Blended. Meta typically lower than Google Search. |
| Monthly conversions | 250+ purchases | Seasonal — expect 300+ in Q4, 200+ in Q1 |

## Primary conversion event

`Purchase` — tracked via Meta Pixel (browser-side) and server-side via Stape. Google Ads tracks the same event via Google Ads conversion tag firing on the Shopify order confirmation page.

## Tracking stack

- **GTM Web Container:** GTM-XXXXXXX
- **Stape Server Container:** sgtm.acmecorp.example.com
- **GA4 Property:** 123456789
- **Meta Pixel:** 9876543210
- **Google Ads Conversion Tag:** AW-1234567890/AbCdEf

## Google Workspace

- **Drive folder:** Shared folder "Acme Corp — Agency" in agency Drive
- **performance_log_sheet_id:** `1aBcDeFgHiJkLmNoPqRsTuVwXyZ_placeholder`
- **Media plan Sheet ID:** `1zYxWvUtSrQpOnMlKjIhGfEdCbA_placeholder`

## Brand voice notes

Acme Corp is a practical, no-nonsense brand. Think Williams-Sonoma meets Home Depot — premium quality, accessible tone. Avoid overly playful language. Product names are specific: "Acme ProSlice Chef's Knife" not "our amazing knife."

## Current campaign structure

### Meta Ads
- **Prospecting:** CBO campaign, 3 ad sets (broad US, interest-based "cooking enthusiasts", lookalike 1% of purchasers). 3–5 ads per ad set.
- **Retargeting:** Separate CBO campaign, 2 ad sets (website visitors 7-day, add-to-cart abandoners 14-day).
- **Budget split:** ~60% prospecting, ~40% retargeting.

### Google Ads
- **Search — Brand:** Exact match on "Acme Corp" variants. Target impression share 95%.
- **Search — Non-brand:** Broad match + Target CPA bidding. Keywords around "chef's knife," "kitchen tools," "cooking accessories."
- **Shopping:** Standard Shopping campaign, Target ROAS bidding.
- **Budget split:** ~20% brand, ~50% non-brand search, ~30% Shopping.

## Notes

- Acme's Shopify store runs a 10% discount code on first purchase. This affects AOV calculations — ROAS targets account for the discount.
- Attribution discrepancy between Meta and GA4 is typically 15–25%. We report Meta's numbers in the brief with a caveat, and use GA4 as a sanity check.
- Q4 2025 holiday campaign post-mortem is on file. Key learning: creative fatigue hit earlier than expected.
