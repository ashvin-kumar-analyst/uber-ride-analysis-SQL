USE uber_analytics;

-- 1.  Show the 10 longest completed rides
 SELECT 
 ride_id,city,distance_km,fare_amount
 FROM rides
 WHERE ride_status = 'Completed'
 ORDER BY  distance_km DESC
 LIMIT 10;
 
-- 2.  Count customers by customer type 
 SELECT 
 customer_type,
 count(*) as total_customers
 FROM customers 
 GROUP BY customer_type
 
-- 3.  List drivers with rating 4.5 or above
  SELECT 
 driver_id,driver_name,city,driver_rating
 FROM drivers
 WHERE driver_rating >= 4.5;
 
 -- 4.  Count rides where surge multiplier is above 1.5 
  SELECT 
  count(*) as surge_rides
  FROM rides 
  WHERE surge_multiplier > 1.5;
  
  -- 5.  Average driver rating by city (highest first)
  SELECT
  city, ROUND(avg(driver_rating),2) as driver_rates
  FROM drivers 
  GROUP  BY city
  ORDER BY driver_rates DESC;
  
  -- 6.  Rides where pickup zone and drop zone are the same
   SELECT
   count(*) as rides_count
   FROM rides 
   WHERE pickup_zone= drop_zone;
   
   -- 7.  Total number and amount of refunded payments
   SELECT
    COUNT(*) AS refunded_txns ,
    ROUND(sum(payment_amount),2) as refunded_payments
    FROM payments
    WHERE payment_status = 'Refunded'
   
   -- 8.   Rides cancelled by driver in Patna
    SELECT
    count(*) AS patna_driver_cancel
    FROM rides
    WHERE city ='Patna'
    AND ride_status ='Cancelled by Driver';
    
    -- 9.  Customers who signed up on or after 1 July 2025
  SELECT
    COUNT(*) AS new_signups
	FROM customers
	WHERE signup_date >= '2025-07-01';
   
    -- 10.  Drivers who joined on or after 1 Jan 2024
    SELECT 
     COUNT(*) AS recent_drivers
      FROM drivers
	 WHERE join_date >= '2024-01-01';
	
    -- 11. Failed payments by payment method
      SELECT 
      payment_method, 
      count(*) as failed_payments
      FROM payments
      WHERE payment_status ='Failed'
      GROUP BY 1 
      ORDER BY 2 DESC; 
      
      -- 12. Complaints that are not resolved yet (Pending or Escalated)
 SELECT 
   resolution_status, 
   COUNT(*) AS total_complaints
   FROM complaints
   WHERE resolution_status IN ('Pending', 'Escalated')
   GROUP BY resolution_status;
   
   -- 13. Evening rides (6 PM to 10 PM)
   SELECT 
   COUNT(*) AS evening_rides
   FROM rides
   WHERE HOUR(ride_time) BETWEEN 18 AND 22;
  
  -- 14. Weekend rides (Saturday and Sunday)
  SELECT 
  COUNT(*) AS weekend_rides
  FROM rides 
  where dayofweek(ride_date) IN (1,7);
  
  -- 15. Customers who never booked any ride
  SELECT 
     COUNT(*) AS customers_never_booked
     FROM customers c
     LEFT JOIN rides r ON c.customer_id = r.customer_id
	WHERE r.ride_id IS NULL; 
  
 
 