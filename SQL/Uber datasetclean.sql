
 USE uber_analytics;
 
 -- 1. Row counts
 
SELECT 'customers' AS Uber_table, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'drivers', COUNT(*) FROM drivers
UNION ALL SELECT 'rides', COUNT(*) FROM rides
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'complaints', COUNT(*) FROM complaints;

-- 2. Convert date columns

ALTER TABLE rides modify ride_date DATE , modify ride_time TIME ;
ALTER TABLE customers modify signup_date DATE;
ALTER TABLE drivers modify join_date DATE;
ALTER TABLE complaints modify complaint_date DATE;
DESCRIBE rides;

-- 3. Missing values check
SELECT
SUM(customer_id IS NULL) AS missing_ids,SUM(customer_name IS NULL) AS missing_name,
SUM(city IS NULL) AS missing_city,SUM(signup_date IS NULL) AS missing_date
FROM customers ;
SELECT SUM(driver_id IS NULL) AS null_driver_ids, SUM(city IS NULL) AS null_cities,
       SUM(driver_rating IS NULL) AS null_ratings 
       FROM drivers;
 SELECT SUM(ride_id IS NULL) AS null_ride_ids, SUM(customer_id IS NULL) AS null_customer_ids,
       SUM(driver_id IS NULL) AS null_driver_ids, SUM(ride_status IS NULL) AS null_statuses,
       SUM(fare_amount IS NULL) AS null_fares 
       FROM rides;
  SELECT SUM(payment_id IS NULL) AS null_payment_ids, SUM(ride_id IS NULL) AS null_ride_ids,
       SUM(payment_method IS NULL) AS null_methods, SUM(payment_status IS NULL) AS null_statuses,
       SUM(payment_amount IS NULL) AS null_amounts 
       FROM payments;
  SELECT SUM(complaint_id IS NULL) AS null_complaint_ids, SUM(ride_id IS NULL) AS null_ride_ids,
       SUM(complaint_type IS NULL) AS null_types, SUM(resolution_status IS NULL) AS null_statuses,
       SUM(complaint_date IS NULL) AS null_dates 
       FROM complaints;   
  
  -- 4. Duplicate check
  
   SELECT 'customers' AS Uber_tabe,
       COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_ids
FROM customers

UNION ALL

SELECT 'drivers',
       COUNT(*) - COUNT(DISTINCT driver_id)
FROM drivers

UNION ALL

SELECT 'rides',
       COUNT(*) - COUNT(DISTINCT ride_id)
FROM rides

UNION ALL

SELECT 'payments',
       COUNT(*) - COUNT(DISTINCT payment_id)
FROM payments

UNION ALL

SELECT 'complaints',
       COUNT(*) - COUNT(DISTINCT complaint_id)
FROM complaints;

-- 5. Inconsistent text values

select distinct ride_status from rides;
select distinct payment_status from payments;
select distinct payment_method from payments;

-- 6. Invalid numeric values
  
SELECT * FROM rides WHERE distance_km <= 0 OR duration_min <= 0 OR fare_amount < 0 OR surge_multiplier < 1;
SELECT * FROM drivers WHERE driver_rating < 1 OR driver_rating > 5;

-- 7. Cleaned views

CREATE OR REPLACE VIEW vw_customers_clean AS
SELECT customer_id, TRIM(customer_name) AS customer_name, TRIM(city) AS city, signup_date,
       TRIM(customer_type) AS customer_type FROM customers;

CREATE OR REPLACE VIEW vw_drivers_clean AS
SELECT driver_id, TRIM(driver_name) AS driver_name, TRIM(city) AS city, TRIM(vehicle_type) AS vehicle_type,
       join_date, driver_rating FROM drivers;

CREATE OR REPLACE VIEW vw_rides_clean AS
SELECT ride_id, customer_id, driver_id, ride_date, ride_time, TRIM(city) AS city,
       TRIM(pickup_zone) AS pickup_zone, TRIM(drop_zone) AS drop_zone, distance_km, duration_min,
       CASE WHEN LOWER(TRIM(ride_status)) = 'completed' THEN 'Completed'
            WHEN LOWER(TRIM(ride_status)) = 'cancelled by customer' THEN 'Cancelled by Customer'
            WHEN LOWER(TRIM(ride_status)) = 'cancelled by driver' THEN 'Cancelled by Driver'
            WHEN LOWER(TRIM(ride_status)) = 'no driver found' THEN 'No Driver Found'
            ELSE TRIM(ride_status) END AS ride_status,
       fare_amount, surge_multiplier FROM rides;

CREATE OR REPLACE VIEW vw_payments_clean AS
SELECT payment_id, ride_id,
       CASE WHEN LOWER(TRIM(payment_method)) = 'upi' THEN 'UPI'
            WHEN LOWER(TRIM(payment_method)) = 'cash' THEN 'Cash'
            WHEN LOWER(TRIM(payment_method)) = 'credit card' THEN 'Credit Card'
            WHEN LOWER(TRIM(payment_method)) = 'wallet' THEN 'Wallet'
            ELSE TRIM(payment_method) END AS payment_method,
       CASE WHEN LOWER(TRIM(payment_status)) = 'successful' THEN 'Successful'
            WHEN LOWER(TRIM(payment_status)) = 'failed' THEN 'Failed'
            WHEN LOWER(TRIM(payment_status)) = 'refunded' THEN 'Refunded'
            ELSE TRIM(payment_status) END AS payment_status,
       payment_amount FROM payments;

CREATE OR REPLACE VIEW vw_complaints_clean AS
SELECT complaint_id, ride_id, TRIM(complaint_type) AS complaint_type,
       TRIM(resolution_status) AS resolution_status, complaint_date FROM complaints;

-- Verify

SELECT * FROM vw_rides_clean LIMIT 20;
SELECT * FROM vw_customers_clean LIMIT 20;
SELECT * FROM vw_complaints_clean LIMIT 20;
SELECT * FROM vw_payments_clean LIMIT 20;
SELECT * FROM vw_drivers_clean LIMIT 20;

  
     





