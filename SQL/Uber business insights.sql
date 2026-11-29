USE uber_analytics;

 -- 1. Surge vs normal rides
 -- Business Insight: Checks if surge rides earn more than normal rides.
 
  select 
   CASE WHEN surge_multiplier > 1 THEN 'Surge' ELSE 'Normal' END AS ride_type,
   COUNT(*) AS Total_rides,
   ROUND(AVG(fare_amount),2) AS avg_fare
   FROM rides
   group by ride_type;
   
-- 2.  Revenue by customer type
-- Business Insight: Shows which customer segment brings the most revenue.
	
    SELECT c.customer_type, COUNT(*) AS completed_rides,
       ROUND(SUM(r.fare_amount),2) AS revenue, ROUND(AVG(r.fare_amount),2) AS avg_fare
       FROM rides r
       JOIN customers c ON r.customer_id = c.customer_id
       WHERE r.ride_status = 'Completed'
       GROUP BY c.customer_type
       ORDER BY revenue DESC;
    
-- 3. Weekday vs weekend revenue
-- Business Insight: Compares demand and fare on weekdays and weekends.

	SELECT CASE WHEN DAYOFWEEK(ride_date) IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END AS day_type,
	COUNT(*) AS completed_rides, ROUND(SUM(fare_amount),2) AS revenue, ROUND(AVG(fare_amount),2) AS avg_fare
    FROM rides
    WHERE ride_status = 'Completed'
    GROUP BY day_type;

-- 4. Potential revenue lost from failed rides
-- Business Insight: Shows how much fare value is lost due to cancellations and no driver found.

SELECT ride_status, COUNT(*) AS rides, ROUND(SUM(fare_amount),2) AS potential_revenue_lost
FROM rides
WHERE ride_status <> 'Completed'
GROUP BY ride_status
ORDER BY potential_revenue_lost DESC;

-- 5. Failed payments on completed rides
-- Business Insight: Rides were completed but payment failed, so this money is at risk.

SELECT COUNT(*) AS failed_payments, ROUND(SUM(p.payment_amount),2) AS amount_at_risk
FROM payments p
JOIN rides r ON p.ride_id = r.ride_id
WHERE r.ride_status = 'Completed' AND p.payment_status = 'Failed';

-- 6. Driver performance by joining year
-- Business Insight: Checks whether newer drivers perform worse than experienced drivers.

SELECT YEAR(d.join_date) AS join_year, COUNT(DISTINCT d.driver_id) AS drivers,
       COUNT(*) AS rides,
       ROUND(100 * SUM(r.ride_status = 'Completed') / COUNT(*), 2) AS completion_pct,
       ROUND(AVG(d.driver_rating),2) AS avg_rating
FROM rides r
JOIN drivers d ON r.driver_id = d.driver_id
GROUP BY YEAR(d.join_date)
ORDER BY join_year;

-- 7. Complaints per 1,000 rides by city
-- Business Insight: Finds cities where service quality needs attention.

   SELECT r.city,
   ROUND(1000 * COUNT(k.complaint_id) / COUNT(DISTINCT r.ride_id), 2) AS complaints_per_1000_rides
   FROM rides r
   LEFT JOIN complaints k ON r.ride_id = k.ride_id
   GROUP BY r.city
   ORDER BY complaints_per_1000_rides DESC;

-- 8. Does driver rating affect driver cancellations?
-- Business Insight: Checks if low-rated drivers cancel more often.

SELECT CASE WHEN d.driver_rating <= 3.5 THEN '3.5 or below'
            WHEN d.driver_rating <= 4.0 THEN '3.6 - 4.0'
            WHEN d.driver_rating <= 4.5 THEN '4.1 - 4.5'
            ELSE '4.6 - 5.0' END AS rating_band,
       COUNT(*) AS rides,
       ROUND(100 * SUM(r.ride_status = 'Cancelled by Driver') / COUNT(*), 2) AS driver_cancel_pct
       FROM rides r
       JOIN drivers d ON r.driver_id = d.driver_id
	   GROUP BY rating_band
       ORDER BY MIN(d.driver_rating);

-- 9. Fare per km by trip distance
-- Business Insight: Shows whether short or long trips earn more per kilometre.

SELECT CASE WHEN distance_km <= 3 THEN '0-3 km'
            WHEN distance_km <= 8 THEN '3-8 km'
            WHEN distance_km <= 15 THEN '8-15 km'
            ELSE 'Above 15 km' END AS distance_band,
       COUNT(*) AS completed_rides,
       ROUND(AVG(fare_amount),2) AS avg_fare,
       ROUND(SUM(fare_amount) / SUM(distance_km), 2) AS fare_per_km
      FROM rides
      WHERE ride_status = 'Completed'
      GROUP BY distance_band
      ORDER BY MIN(distance_km);

-- 10. Repeat customers 
-- Business Insight: Shows customer loyalty (customers with 2 or more completed rides).

WITH cust AS (
  SELECT customer_id, COUNT(*) AS rides_count
  FROM rides
  WHERE ride_status = 'Completed'
  GROUP BY customer_id
)
SELECT COUNT(*) AS customers_who_rode, SUM(rides_count >= 2) AS repeat_customers
FROM cust;

-- 11. City ranking by revenue
-- Business Insight: Ranks cities by revenue to decide where to invest first.

WITH city_rev AS (
  SELECT city, SUM(fare_amount) AS revenue
  FROM rides
  WHERE ride_status = 'Completed'
  GROUP BY city
)
SELECT city, ROUND(revenue,2) AS revenue,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM city_rev;


-- INSIGHTS
-- 1. Surge rides have the same average fare (Rs 143) as normal rides, so surge is not adding revenue.
-- 2. Cancellations and no-driver cases lose about Rs 7.78 lakh in fare value (around 28% of earned revenue).
-- 3. 949 completed rides had failed payments (Rs 1.34 lakh at risk); a payment retry flow can recover this.
-- 4. About 77% of customers are repeat customers (5,578 of 7,254), and Regular customers bring the most revenue (about 44%).
-- 5. Short trips (up to 3 km) earn Rs 31.97/km vs Rs 17.57/km above 15 km, and Patna has the most complaints per 1,000 rides (38.8).


   