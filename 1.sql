CREATE TABLE trips (
    fare_amount DOUBLE PRECISION,
    pickup_datetime TEXT,
    pickup_longitude DOUBLE PRECISION,
    pickup_latitude DOUBLE PRECISION,
    dropoff_longitude DOUBLE PRECISION,
    dropoff_latitude DOUBLE PRECISION,
    passenger_count INT,
    hour INT,
    day TEXT,
    month INT
);

select * from trips

--Peak Demand vs Revenue======>hours with the most revenue
SELECT 
    hour,
    COUNT(*) AS total_trips,
    AVG(fare_amount), 2AS avg_fare,
    ROUND(SUM(fare_amount), 2) AS total_revenue
FROM trips
GROUP BY hour
ORDER BY total_trips DESC;

--Busy vs Profitable Hours====>Some hours = high trips but low revenue
select hour,count(*) as tripss,sum(fare_amount) as revenue
from trips
group by hour
order by revenue DESC;

--Customer Behavior Analysis====>Most users travel solo
select passenger_count,count(*) as tripp,AVG(fare_amount)
from trips
group by passenger_count
order by tripp DESC;

--High Value Trips=====>Premium customers / long rides
select * 
from trips
where fare_amount>40
order by fare_amount DESC;

--no of rides per fare_category
select 
case 
when fare_amount<10 then 'Low'
 when fare_amount between 10 and 30 then 'Medium'
else 'High'
end
AS fare_category,count(*)
from trips
GROUP BY fare_category;

--Day-wise Demand Pattern
SELECT 
    day,
    COUNT(*) AS total_trips,
    AVG(fare_amount) AS avg_fare
FROM trips
GROUP BY day
ORDER BY total_trips DESC;

--Month-wise Demand Pattern
SELECT 
    month,
    COUNT(*) AS trips,
    SUM(fare_amount) AS revenue
FROM trips
GROUP BY month
ORDER BY month;

--Demand Segmentation====>
SELECT 
    CASE 
        WHEN hour BETWEEN 6 AND 11 THEN 'Morning'
        WHEN hour BETWEEN 12 AND 17 THEN 'Afternoon'
        WHEN hour BETWEEN 18 AND 22 THEN 'Evening'
        ELSE 'Night'
    END AS time_slot,
    COUNT(*) AS trips
FROM trips
GROUP BY time_slot
ORDER BY trips DESC;

--distance calculation
SELECT 
    *,
    SQRT(
        POWER(dropoff_latitude - pickup_latitude, 2) +
        POWER(dropoff_longitude - pickup_longitude, 2)
    ) AS approx_distance
FROM trips;

--revenue per distance
SELECT 
ROUND(
    AVG(
        fare_amount / NULLIF(
            SQRT(
                POWER(dropoff_latitude - pickup_latitude, 2) +
                POWER(dropoff_longitude - pickup_longitude, 2)
            ), 0
        )
    )::NUMERIC, 2
) AS revenue_per_unit_distance
FROM trips;


--peak loation analysis
SELECT 
ROUND(pickup_latitude::NUMERIC, 2) AS lat,
ROUND(pickup_longitude::NUMERIC, 2) AS lon,
COUNT(*) AS trips
FROM trips
GROUP BY lat, lon
ORDER BY trips DESC
LIMIT 10;

--outlier detection
SELECT *
FROM trips
WHERE fare_amount > (
    SELECT AVG(fare_amount) + 3 * STDDEV(fare_amount)
    FROM trips
);

--
CREATE VIEW trip_summary AS
SELECT 
    hour,
    COUNT(*) AS trips,
    AVG(fare_amount) AS avg_fare
FROM trips
GROUP BY hour;

---------------------------------------------------------------
SELECT 
    hour,
    COUNT(*) AS trips,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS rank
FROM trips
GROUP BY hour;
----------------------------------------------------------------
--Weekday vs Weekend Analysis
SELECT 
    CASE 
        WHEN day IN ('Saturday','Sunday') THEN 'Weekend'
        ELSE 'Weekday'
    END AS type,
    COUNT(*) AS trips,
    AVG(fare_amount) AS avg_fare
FROM trips
GROUP BY type;
-------------------------------------------------------------------
--Peak Hour per Day
SELECT day, hour, trips
FROM (
    SELECT 
        day,
        hour,
        COUNT(*) AS trips,
        RANK() OVER (PARTITION BY day ORDER BY COUNT(*) DESC) AS rnk
    FROM trips
    GROUP BY day, hour
) t
WHERE rnk = 1;
--------------------------------------------------------------------
--Fare Trend by Time Slot
SELECT 
    CASE 
        WHEN hour BETWEEN 6 AND 11 THEN 'Morning'
        WHEN hour BETWEEN 12 AND 17 THEN 'Afternoon'
        WHEN hour BETWEEN 18 AND 22 THEN 'Evening'
        ELSE 'Night'
    END AS time_slot,
    AVG(fare_amount) AS avg_fare
FROM trips
GROUP BY time_slot;
-----------------------------------------------------------------------
--Running Total Revenue
SELECT 
    hour,
    SUM(fare_amount) AS revenue,
    SUM(SUM(fare_amount)) OVER (ORDER BY hour) AS running_total
FROM trips
GROUP BY hour;
-------------------------------------------------------------------------
--Data Skew Check
SELECT 
    MIN(fare_amount),
    MAX(fare_amount),
    AVG(fare_amount),
    STDDEV(fare_amount)
FROM trips;

---------------------------------------------------------------------------
-- duplicate check
SELECT COUNT(*)
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY pickup_datetime, pickup_latitude, pickup_longitude
           ) AS rn
    FROM trips
) t
WHERE rn > 1;