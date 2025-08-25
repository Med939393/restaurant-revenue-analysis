SELECT * FROM restaurant;
`Weekday Reservations`
select Name,count(*)  from restaurant  group by 1 where count(*)  > 1 

with cte as ( select *, row_number() over (partition by Name order by Revenue ) as rn   FROM restaurant)

select * from cte where rn > 1 

SELECT Cuisine FROM restaurant where trim(Cuisine) != Cuisine

with cte as ( select   `Weekend Reservations` ,
 round(sum(Revenue),2) as total_revenue  from restaurant group by 1) , cte1 as (
  select `Weekend Reservations` ,total_revenue,round(sum(total_revenue) over (order by `Weekend Reservations` ),2) as moving_revenues,
  lag(total_revenue) over (order by `Weekend Reservations`  ) as previous_revenue,
  
  round(total_revenue-lag(total_revenue) over (order by `Weekend Reservations`  ),2) as differance
  from cte )
  
  select  `Weekend Reservations` ,total_revenue,moving_revenues, previous_revenue
, differance
 ,
CASE 
  WHEN differance < 0 THEN '📉 Decrease'
  WHEN differance > 0 THEN '📈 Increase'
  ELSE '⏸️ No change'
END AS Revenue_segmentation,
   CONCAT(ROUND((total_revenue - previous_revenue) / NULLIF(previous_revenue, 0) * 100, 2), '%' ) AS percent_change
  from cte1
-----

with cte as ( select   `Weekday Reservations` ,
 round(sum(Revenue),2) as total_revenue  from restaurant group by 1) , cte1 as (
  select `Weekday Reservations` ,total_revenue,round(sum(total_revenue) over (order by `Weekday Reservations` ),2) as moving_revenues,
  lag(total_revenue) over (order by `Weekday Reservations`  ) as previous_revenue,
  
  round(total_revenue-lag(total_revenue) over (order by `Weekday Reservations`  ),2) as differance
  from cte )
  
  select  `Weekday Reservations` ,total_revenue,moving_revenues, previous_revenue
, differance
 ,
CASE 
  WHEN differance < 0 THEN '📉 Decrease'
  WHEN differance > 0 THEN '📈 Increase'
  ELSE '⏸️ No change'
END AS Revenue_segmentation,
   CONCAT(ROUND((total_revenue - previous_revenue) / NULLIF(previous_revenue, 0) * 100, 2), '%' ) AS percent_change
  from cte1 where `Weekday Reservations` in (5,10,15,20,25,30,35,40,45,50, 55, 60 ,65, 70, 75 ,80, 85) and differance > 0 
  
  
  
  -- View for Weekend Reservations
CREATE VIEW restaurant.weekend_revenue_analysis AS
WITH cte AS (
  SELECT `Weekend Reservations`, ROUND(SUM(Revenue), 2) AS total_revenue
  FROM restaurant
  GROUP BY 1
),
cte1 AS (
  SELECT `Weekend Reservations`, total_revenue,
         ROUND(SUM(total_revenue) OVER (ORDER BY `Weekend Reservations`), 2) AS moving_revenues,
         LAG(total_revenue) OVER (ORDER BY `Weekend Reservations`) AS previous_revenue,
         ROUND(total_revenue - LAG(total_revenue) OVER (ORDER BY `Weekend Reservations`), 2) AS differance
  FROM cte
)
SELECT `Weekend Reservations`, total_revenue, moving_revenues, previous_revenue, differance,
       CASE 
         WHEN differance < 0 THEN '📉 Decrease'
         WHEN differance > 0 THEN '📈 Increase'
         ELSE '⏸️ No change'
       END AS Revenue_segmentation,
       CONCAT(ROUND((total_revenue - previous_revenue) / NULLIF(previous_revenue, 0) * 100, 2), '%') AS percent_change
FROM cte1;


-- View for Weekday Reservations
CREATE VIEW restaurant.weekday_revenue_analysis AS
WITH cte AS (
  SELECT `Weekday Reservations`, ROUND(SUM(Revenue), 2) AS total_revenue
  FROM restaurant
  GROUP BY 1
),
cte1 AS (
  SELECT `Weekday Reservations`, total_revenue,
         ROUND(SUM(total_revenue) OVER (ORDER BY `Weekday Reservations`), 2) AS moving_revenues,
         LAG(total_revenue) OVER (ORDER BY `Weekday Reservations`) AS previous_revenue,
         ROUND(total_revenue - LAG(total_revenue) OVER (ORDER BY `Weekday Reservations`), 2) AS differance
  FROM cte
)
SELECT `Weekday Reservations`, total_revenue, moving_revenues, previous_revenue, differance,
       CASE 
         WHEN differance < 0 THEN '📉 Decrease'
         WHEN differance > 0 THEN '📈 Increase'
         ELSE '⏸️ No change'
       END AS Revenue_segmentation,
       CONCAT(ROUND((total_revenue - previous_revenue) / NULLIF(previous_revenue, 0) * 100, 2), '%') AS percent_change
FROM cte1
WHERE `Weekday Reservations` IN (5,10,15,20,25,30,35,40,45,50,55,60,65,70,75,80,85)
  AND differance > 0;