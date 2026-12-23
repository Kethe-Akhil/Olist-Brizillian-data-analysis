USE PRT
/*TOTAL AMOUNT */
ALTER VIEW sales_fireght_amount
AS
(SELECT COUNT(DISTINCT ord.order_id) AS total_orders
,SUM(orditm.price) AS total_amount,
SUM(orditm.freight_value) AS freight_value
FROM orders AS ord JOIN order_items AS orditm 
ON ord.order_id=orditm.order_id
WHERE ord.order_status='delivered'
)
SELECT*FROM sales_fireght_amount
/*MONTHLY REVENUE AND ORDERS*/
WITH moonth_Rev AS
(
SELECT DATEFROMPARTS(YEAR(ord.order_purchase_timestamp),
MONTH(ord.order_purchase_timestamp),1) AS months
--YEAR(ord.order_purchase_timestamp) AS yr,
--MONTH(ord.order_purchase_timestamp) AS mnth
,SUM(orditm.price) AS total_rev,
SUM(orditm.freight_value) AS total_fr_rev,SUM(orditm.price+orditm.freight_value) AS
total_ord_fre_rev
FROM orders AS ord JOIN order_items AS orditm 
ON ord.order_id=orditm.order_id
WHERE ord.order_status='delivered'
GROUP BY DATEFROMPARTS(YEAR(ord.order_purchase_timestamp),
MONTH(ord.order_purchase_timestamp),1) 
),
lagged_rev AS
(SELECT mc.month_date,COALESCE(mr.total_ord_fre_rev,0) AS total_rev,
LAG(COALESCE(mr.total_ord_fre_rev,0),1)OVER(ORDER BY mc.month_date)
AS previous_month_amount
FROM month_calendar AS mc LEFT JOIN moonth_rev AS mr ON 
mc.month_date=mr.months
),
monthly_growth AS 
(SELECT month_date,total_rev,previous_month_amount,
(total_rev-previous_month_amount)*100.0
/NULLIF(previous_month_amount,0) AS
monthly_increase
FROM lagged_rev
)
SELECT*FROM monthly_growth

/*AVG_REV_PRODUCT*/
ALTER VIEW order_rev AS
(SELECT DISTINCT ord.order_id,
SUM(orditm.price+orditm.freight_value) AS order_rev
FROM orders AS ord INNER JOIN order_items AS orditm
ON orditm.order_id=ord.order_id
WHERE ord.order_status='delivered'
GROUP BY ord.order_id
)
SELECT AVG(order_rev) AS ARO FROM order_rev
/*REV_PER_PRODUCT*/
ALTER VIEW rev_per_category AS
(SELECT prd.product_category_name AS pcn,SUM(orditm.price) AS total_per_c
FROM order_items AS orditm JOIN orders AS ord
ON ord.order_id=orditm.order_id
JOIN products AS prd ON orditm.product_id=prd.product_id
WHERE ord.order_status='delivered'
GROUP BY prd.product_category_name
)
GO 
SELECT*,
DENSE_RANK()OVER(ORDER BY total_per_c DESC) AS rank_per_rev,
total_per_c*100.00/NULLIF(SUM(total_per_c) OVER(),0) AS rev_contributtion
FROM rev_per_category
/*TOP_REV_PRODUCTS*/
ALTER VIEW top_rev_prds AS
( SELECT DISTINCT prd.product_id,COUNT(orditm.order_item_id) AS
total_prds_sold,SUM(orditm.price) AS rev_gen
FROM products AS prd JOIN order_items AS orditm
ON prd.product_id=orditm.product_id JOIN
orders AS ord ON ord.order_id=orditm.order_id
WHERE ord.order_status='delivered'
GROUP BY  prd.product_id
)
GO
SELECT product_id,total_prds_sold,rev_gen,DENSE_RANK()OVER(ORDER BY rev_gen DESC) Ranked
FROM top_rev_prds
/*REVENUE BY SELLERS*/
CREATE VIEW sel_rev AS(
SELECT DISTINCT slr.seller_id,SUM(orditm.price) AS rev_slr,
COUNT(DISTINCT ord.order_id) AS total_orders
FROM orders AS ord JOIN order_items AS orditm ON orditm.order_id=ord.order_id
JOIN sellers AS slr ON slr.seller_id=orditm.seller_id
WHERE ord.order_status='delivered'
GROUP BY slr.seller_id
)
GO
SELECT*FROM sel_rev
/*REVENUE DISTRIBUTION*/
SELECT intervals,SUM(order_rev) AS total_rev,MIN(order_rev) AS min_amount
,MAX(order_rev) AS max_amount 
FROM (SELECT order_rev,NTILE(5)OVER(ORDER BY order_rev DESC) AS intervals
FROM order_rev) AS revenue_groups
GROUP BY intervals
/*month_revenue*/
ALTER VIEW monthly_revenue AS
(SELECT MONTH(ord.order_purchase_timestamp) AS months
,SUM(orditm.price) AS total_amount FROM orders AS ord
JOIN order_items AS orditm ON orditm.order_id=ord.order_id
WHERE ord.order_status='delivered'
GROUP BY MONTH(ord.order_purchase_timestamp)
)
GO 
SELECT months,total_amount,AVG(total_amount)OVER() AS average
FROM monthly_revenue
WHERE total_amount=(SELECT MIN(total_amount) FROM monthly_revenue) OR
      total_amount=(SELECT MAX(total_amount) FROM monthly_revenue)

/*Revenue Performance by Payment Type*/
WITH payment_rev AS
(
	SELECT pay.payment_type,SUM(pay.payment_value) AS total_amount,
	COUNT(DISTINCT pay.order_id) AS total_orders
	FROM payments AS pay JOIN orders AS ord
	ON ord.order_id=pay.order_id
	WHERE ord.order_status='delivered'
	GROUP BY pay.payment_type
)
SELECT*FROM payment_rev
/*overall analysis*/
SELECT
    COUNT(DISTINCT ord.order_id) AS total_delivered_orders,
    SUM(oi.price) AS total_product_revenue,
    SUM(oi.freight_value) AS total_freight_revenue,
    SUM(oi.price + oi.freight_value) AS total_revenue,
    AVG(ov.order_rev) AS average_order_value,
    MAX(ov.order_rev) AS highest_revenue_order,
    MIN(ov.order_rev) AS lowest_revenue_order
FROM orders ord
JOIN order_items oi
    ON ord.order_id = oi.order_id
JOIN order_rev ov
    ON ord.order_id = ov.order_id
WHERE ord.order_status = 'delivered';
	



