USE prt
/*ORDER ANALYSIS*/
WITH order_delivery_rate AS 
(SELECT COUNT(DISTINCT ord.order_id) AS total_orders,COUNT(CASE WHEN ord.order_status='delivered' THEN 1 END) AS
delivered_orders,COUNT(CASE WHEN ord.order_status='canceled' THEN 1 END)AS canceled_orders,
COUNT(CASE WHEN ord.order_status='shipped' THEN 1 END) AS shipped_ords,
COUNT(CASE WHEN ord.order_status='unavailable' THEN 1 END) AS unavailable_ords,
COUNT(CASE WHEN ord.order_status='created' THEN 1 END) AS created_order,
COUNT(CASE WHEN ord.order_status='invoiced' THEN 1 END) AS invoiced_ords,
COUNT(CASE WHEN ord.order_status='processing' THEN 1 END) AS processed_ord,
COUNT(CASE WHEN ord.order_status='approved' THEN 1 END) AS approved_ord
FROM orders AS ord
),
Delivery_Rate AS 
(
SELECT total_orders,delivered_orders,
delivered_orders*100.0/NULLIF(total_orders,0)AS delivery_rate,
canceled_orders,shipped_ords,unavailable_ords
,created_order,
processed_ord,invoiced_ords,approved_ord
FROM order_delivery_rate
)
SELECT*FROM Delivery_Rate

/*order_status_distrbution rate*/
SELECT ord.order_status,COUNT(DISTINCT ord.order_id) AS total_orders,
CAST(COUNT(DISTINCT ord.order_id)*100.0/
NULLIF(SUM(COUNT(DISTINCT ord.order_id)) OVER(),0) AS DECIMAL(10,2))AS percentages
FROM orders AS ord
GROUP BY ord.order_status

/*monthly_analysis*/
SELECT FORMAT(order_purchase_timestamp,'yyyy-MM') AS dates,
ord.order_status,COUNT(DISTINCT ord.order_id) AS total_orders_status,
SUM(COUNT(DISTINCT ord.order_id)) 
OVER(PARTITION BY FORMAT(order_purchase_timestamp,'yyyy-MM')) AS per_month_sales
,COUNT(DISTINCT ord.order_id)*100.0/NULLIF(SUM(COUNT(DISTINCT ord.order_id)) 
OVER(PARTITION BY FORMAT(order_purchase_timestamp,'yyyy-MM')),0) AS monthly_rate_order_status
FROM orders AS ord
GROUP BY FORMAT(order_purchase_timestamp,'yyyy-MM'),ord.order_status
ORDER BY FORMAT(order_purchase_timestamp,'yyyy-MM') ASC

/*MONTHLY GROWTH ORDERS*/
WITH clean_orders AS
(
    SELECT order_id,
           TRY_CAST(order_purchase_timestamp AS DATETIME) AS valid_timestamp
    FROM orders
    WHERE TRY_CAST(order_purchase_timestamp AS DATETIME) IS NOT NULL
),
start_end_dates AS
(
   SELECT DATEFROMPARTS(MIN(YEAR(valid_timestamp)), MIN(MONTH(valid_timestamp)), 1) AS start_month,
          DATEFROMPARTS(MAX(YEAR(valid_timestamp)), MAX(MONTH(valid_timestamp)), 1) AS end_month
   FROM clean_orders
),
calender AS 
(
	SELECT start_month AS m_y, end_month
	FROM start_end_dates
	UNION ALL
	SELECT DATEADD(MONTH, 1, m_y), end_month
	FROM calender
	WHERE DATEADD(MONTH, 1, m_y) <= end_month
),
monthly_orders AS
(
    SELECT COUNT(DISTINCT order_id) AS total_orders,
           DATEFROMPARTS(YEAR(valid_timestamp), MONTH(valid_timestamp), 1) AS ord_dates
    FROM clean_orders
    GROUP BY DATEFROMPARTS(YEAR(valid_timestamp), MONTH(valid_timestamp), 1)
),
monthly_matching AS
(
    SELECT COALESCE(mo.total_orders, 0) AS total_orders,
           ca.m_y 
    FROM calender AS ca
    LEFT JOIN monthly_orders AS mo 
        ON ca.m_y = mo.ord_dates
),
monthly_growth AS
(
	SELECT m_y,total_orders,LAG(total_orders,1) OVER(ORDER BY m_y) AS
	prev_month_orders,
	(total_orders-LAG(total_orders,1)
	OVER(ORDER BY m_y))*100.00 /NULLIF(LAG(total_orders,1) OVER(ORDER BY m_y),0)
	AS monthly_growth_rate
	FROM monthly_matching
	)
	SELECT*FROM monthly_growth
/*order basket*/
WITH order_basket AS
(SELECT ord.order_id,
COUNT(DISTINCT orditm.order_item_id) AS total_ordered_items,
(SUM(COUNT(DISTINCT orditm.order_item_id)) OVER())*1.00/
NULLIF(SUM(COUNT(DISTINCT ord.order_id)) OVER(),0) AS avg_basket_size
FROM orders AS ord JOIN order_items AS orditm ON orditm.order_id=ord.order_id
WHERE ord.order_status='delivered'
GROUP BY ord.order_id
),
orders_distribution AS 
(SELECT COUNT(CASE WHEN total_ordered_items=1 THEN 1 END) AS single_ordered,
COUNT(CASE WHEN total_ordered_items=2 THEN 1 END) AS double_orders,
COUNT(CASE WHEN total_ordered_items=3 THEN 1 END) AS thrice_orders,
COUNT(CASE WHEN total_ordered_items>3 THEN 1 END) AS more_then_three
FROM order_basket
)
SELECT*FROM orders_distribution
/*Order Value analysis*/
CREATE VIEW order_value_analysis
AS
	SELECT ord.order_id,
	SUM(orditm.price) AS total_amount_po,SUM(orditm.freight_value) AS
	total_freight_price
	FROM orders AS ord JOIN order_items AS orditm
	ON ord.order_id=orditm.order_id
	WHERE ord.order_status='delivered'
	GROUP BY ord.order_id
	
SELECT
    COUNT(CASE WHEN total_amount_po < 100 THEN 1 END) AS low_val_ords,
    COUNT(CASE WHEN total_amount_po >= 100               
	AND total_amount_po < 250 THEN 1 END) AS med_val_ords,
COUNT(CASE WHEN total_amount_po >= 250
AND total_amount_po < 500 THEN 1 END) AS above_mid_ords,
COUNT(CASE WHEN total_amount_po >= 500
                AND total_amount_po <= 1000 THEN 1 END) AS high_val_ords,
COUNT(CASE WHEN total_amount_po > 1000 THEN 1 END) AS very_high_val_ords
FROM order_value_analysis;

SELECT*FROM order_value_analysis

SELECT AVG(total_amount_po+total_freight_price) AS AOV,AVG(total_amount_po) AS
POV
FROM order_value_analysis

/*ORDER FREQUENCY ANALYSIS*/

ALTER VIEW frequent_orders
AS
	SELECT cust.customer_unique_id,
	COUNT(DISTINCT ord.order_id) AS total_orders
	FROM olist_customers_dataset AS cust 
	JOIN orders AS ord
	ON ord.customer_id=cust.customer_id AND ord.order_status='delivered'
	GROUP BY cust.customer_unique_id

	

SELECT COUNT(CASE WHEN total_orders=1 THEN 1 END) AS single_ordered,
COUNT(CASE WHEN total_orders>1 THEN 1 END) AS multi_ordered,
AVG(CASE WHEN total_orders=1 THEN 1 ELSE 0.0 END)
AS single_rate_of_single
,AVG(CASE WHEN total_orders>1 THEN 1 ELSE 0.0 END)
AS multi_rate
FROM frequent_orders

/*order timing analysis*/
CREATE VIEW order_timing_analysis
AS
	SELECT ord.order_purchase_timestamp AS orders_date,
	ord.order_id AS oid
	FROM orders AS ord
	WHERE ord.order_status='delivered'

SELECT FORMAT(orders_date,'dddd') AS week_day,COUNT(DISTINCT oid)
AS total_orders,
DENSE_RANK() OVER(ORDER BY COUNT(DISTINCT oid) DESC) AS ranked
FROM order_timing_analysis
GROUP BY FORMAT(orders_date,'dddd')

SELECT DATEPART(HOUR, orders_date) AS hour ,
COUNT(DISTINCT oid) AS total_orders_per_hr,
DENSE_RANK() OVER(ORDER BY COUNT(DISTINCT oid) DESC) AS rankh
FROM order_timing_analysis
GROUP BY DATEPART(HOUR, orders_date)
ORDER BY DENSE_RANK() OVER(ORDER BY COUNT(DISTINCT oid) DESC)

/*ORDER FULLFILLMENT */
ALTER VIEW order_full_fill
AS
	SELECT ord.order_id AS oid,ord.order_purchase_timestamp AS opt,
	ord.order_approved_at AS oat,
	ord.order_delivered_carrier_date AS odc,
	ord.order_delivered_customer_date AS odcust
	FROM orders AS ord
	WHERE ord.order_status='delivered'

SELECT oid,DATEDIFF(day,opt,oat) AS purchase_to_approve,
DATEDIFF(DAY,oat,odc) AS approved_to_delivery,
DATEDIFF(DAY,odc,odcust) AS delivery_to_customer
FROM order_full_fill

SELECT AVG(DATEDIFF(day,opt,oat))AS AVG_purchase_to_approve,
AVG(DATEDIFF(DAY,oat,odc)) AS AVG_approved_to_delivery,
AVG(DATEDIFF(DAY,odc,odcust)) AS AVG_delivery_to_customer
FROM order_full_fill

/*Delayed and Problematic Orders.*/
ALTER VIEW delay_problem AS
	SELECT ord.order_id,
	IIF(ord.order_delivered_carrier_date<orditm.shipping_limit_date ,'INTIME',
	IIF(ord.order_delivered_carrier_date=orditm.shipping_limit_date,
	'ON THE DAY','Out_of_time'))
	 AS time_of_delivery
	 FROM orders AS ord JOIN order_items AS orditm
	 ON ord.order_id=orditm.order_id
	 WHERE ord.order_status='delivered'

SELECT time_of_delivery,COUNT(*)*100.00/
NULLIF(SUM(COUNT(*))OVER(),0)
AS avg_tod
FROM delay_problem
GROUP BY time_of_delivery

/*customer_dlivery_analysis*/
CREATE VIEW customer_delivery AS
	SELECT cust.customer_unique_id,
	ord.order_estimated_delivery_date AS oed,
	ord.order_delivered_customer_date AS odc,
	IIF(ord.order_estimated_delivery_date>ord.order_delivered_customer_date,
	'Early',IIF(ord.order_estimated_delivery_date=ord.order_delivered_customer_date,
	'on time','Late')) AS time_of_d
	FROM orders AS ord
	JOIN
	olist_customers_dataset AS cust
	ON cust.customer_id=ord.customer_id

SELECT*FROM customer_delivery