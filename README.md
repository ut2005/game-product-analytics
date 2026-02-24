# Game Product Analytics

## Goal
Analyze player behavior and in-game purchases to identify monetization drivers and spending patterns.

## Dataset
- 1,307,678 transactions  
- Total revenue: 686M  
- Users + race segmentation

## Key results
- Paying users share: 17.7%
- Purchase distribution is heavily skewed: mean >> median
- 76% of sales concentrated in one epic item → product imbalance risk
- Race impact on paying probability is minimal (r ≈ 0.02), but spending behavior differs by race

## Business recommendations
- Diversify assortment to reduce dependency on 1–2 items
- Test bundles/sets for low-performing items
- Segment users by spend (e.g., top 5%) and design targeted offers

## Files
- queries.sql — SQL queries for all calculations

## Tools
PostgreSQL, SQL (CTE, joins, window functions, aggregates)
