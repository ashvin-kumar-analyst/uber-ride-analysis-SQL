# Uber Ride Analysis with MySQL

**Ashvin Kumar** · MySQL 8 · MySQL Workbench

I analysed 25,000 ride requests across 10 Indian cities to see where trips fell through, how often payments failed after completion, and how many customers returned. The dataset covers January–December 2025 and is synthetic. It represents a ride-hailing scenario, not Uber’s actual operations.

[Business queries](SQL/Uber%20business%20insights.sql) · [Results screenshots](Screenshots/) · [CSV files](DATA/)

## Key findings

| Business question | Result | Suggested next step |
|---|---|---|
| How much money was at risk after rides ended? | 949 completed rides had failed payments totalling about ₹1.34 lakh. | Test payment retries and track how much is recovered. |
| What was the value of unfulfilled requests? | Cancellations and requests without a driver accounted for about ₹7.78 lakh in potential fares. | Break these requests down by city and time to identify gaps in driver availability. |
| How often did customers return? | 5,578 of 7,254 customers with a completed ride took at least two, about 77%. | Compare repeat rates by the month of each customer’s first trip. |
| Did surge rides have higher fares? | Both groups averaged about ₹143 per ride. | Compare similar routes, distances and times before drawing conclusions about pricing. |
| How did fares vary with distance? | Completed trips up to 3 km earned ₹31.97/km versus ₹17.57/km for trips over 15 km. | Include driver time and costs before comparing profitability. |

The two payment figures answer different questions. The ₹1.34 lakh relates to services already delivered. The ₹7.78 lakh estimates fares for rides that never happened. Adding them together would overstate the amount available for payment recovery.

## Explore the analysis

1. [Data cleaning](SQL/Uber%20datasetclean.sql) checks row counts, missing values, duplicates and dates across five tables. One completed ride has a recorded distance of zero and was retained.
2. [Practice queries](SQL/Uber%20data%20clean%20querytab.sql) explore ride distances, customer segments and driver ratings using filters, joins and aggregations.
3. [Business analysis](SQL/Uber%20business%20insights.sql) answers 11 questions. Query 5 joins payments to completed rides, query 10 uses a CTE to count repeat customers, and query 11 ranks cities by completed fare value using `RANK()`.

## Run locally

1. Download the repository and create a fresh MySQL 8 database named `uber_analytics`.
2. In MySQL Workbench, import the five [CSV files](DATA/) into tables named after their filenames. Check the row counts against the table below.
3. Run the cleaning script on the working copy. It changes column types. Then run the practice and business queries individually in Workbench.
4. Compare the outputs with the [saved results](Screenshots/).

| Table | Expected rows |
|---|---:|
| customers | 8,000 |
| drivers | 3,000 |
| rides | 25,000 |
| payments | 25,000 |
| complaints | 900 |
