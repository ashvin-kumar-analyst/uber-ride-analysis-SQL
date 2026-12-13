# Uber Ride Analysis using MySQL

SQL analysis of a **synthetic** ride-hailing dataset (not real Uber data) using MySQL Workbench.

## Dataset
- 5 tables: customers (8,000), drivers (3,000), rides (25,000), payments (25,000), complaints (900)
- 10 Indian cities, rides from Jan to Dec 2025

## What I did
1. **Data cleaning** (`sql/Tab1_Data_Cleaning.sql`): checked NULLs, duplicates, text values and invalid numbers across 5 tables, converted date columns, built 5 cleaned views.
2. **Query practice** (`sql/Tab2_Query_Practice.sql`): 15 questions on SELECT, WHERE, GROUP BY, HAVING, IN, BETWEEN and LEFT JOIN.
3. **Business insights** (`sql/Tab3_Business_Insights.sql`): 11 questions using JOINs, CASE, CTEs and the RANK window function.

## Key findings
- Surge rides have the same average fare (about Rs 143) as normal rides, so surge is not adding revenue.
- Cancelled and no-driver rides lose about Rs 7.78 lakh in fare value (about 28% of earned revenue).
- 949 completed rides had failed payments (about Rs 1.34 lakh at risk).
- About 77% of customers are repeat customers (5,578 of 7,254); Regular customers bring the most revenue.
- Short trips (up to 3 km) earn Rs 31.97/km vs Rs 17.57/km above 15 km.

## Data note
One ride has 0 km distance but is marked Completed. I noted it and left it unchanged (1 of 25,000 rows).

## Tools
MySQL 8, MySQL Workbench

## Project structure
```
sql/          -> 3 SQL files (cleaning, practice, business insights)
data/         -> 5 CSV files
screenshots/  -> result screenshots
```

Built as a learning project; queries reviewed and verified against the dataset.
