USE PRT
/*overall product perfomance*/
SELECT product_category_name,total_prd_sold,total_amount
,DENSE_RANK()OVER(ORDER BY total_prd_sold DESC) AS ranked 
FROM(SELECT prd.product_category_name,COUNT(DISTINCT prd.product_id) AS total_prd_sold
,SUM(orditm.price) AS total_amount
FROM order_items AS orditm JOIN orders AS ord 
ON ord.order_id=orditm.order_id
JOIN products AS prd ON prd.product_id=orditm.product_id
WHERE ord.order_status='delivered'
GROUP BY prd.product_category_name) AS prd_performance
/*top selling prods*/
CREATE VIEW top_selling_prd AS
(SELECT prd.product_category_name,COUNT(DISTINCT prd.product_id) AS total_prd_sold
,SUM(orditm.price) AS total_amount
FROM order_items AS orditm JOIN orders AS ord 
ON ord.order_id=orditm.order_id
JOIN products AS prd ON prd.product_id=orditm.product_id
WHERE ord.order_status='delivered'
GROUP BY prd.product_category_name
)
GO 
SELECT TOP(10)*,DENSE_RANK() OVER(ORDER BY total_amount DESC) AS top_ranked
FROM top_selling_prd
/*contribution of the product in total_rev*/
SELECT *,total_amount*100.00/NULLIF(SUM(total_amount)OVER(),0) AS rev_contribution
FROM top_selling_prd
/*product_segmentation*/
SELECT *,NTILE(5)OVER(ORDER BY total_prd_sold) AS category 
FROM top_selling_prd
/*Category-wise product demand analysis.*/
WITH categorize AS
(SELECT prd.product_category_name,SUM(orditm.order_item_id) AS total_item_sold,
COUNT(DISTINCT orditm.order_id) AS total_orders
FROM orders AS ord JOIN order_items AS orditm 
ON ord.order_id=orditm.order_id
JOIN products AS prd ON prd.product_id=orditm.product_id
WHERE ord.order_status='delivered' AND product_category_name IS NOT NULL
GROUP BY prd.product_category_name
)
SELECT *,total_item_sold*1.0/total_orders AS avg_per_order FROM categorize
/*Product Sales Performance Segmentation*/
WITH top_selling_prd AS
(SELECT prd.product_category_name,COUNT(DISTINCT prd.product_id) AS total_prd_sold
,SUM(orditm.price) AS total_amount
FROM order_items AS orditm JOIN orders AS ord 
ON ord.order_id=orditm.order_id
JOIN products AS prd ON prd.product_id=orditm.product_id
WHERE ord.order_status='delivered'
GROUP BY prd.product_category_name
)
SELECT*,NTILE(5)OVER(ORDER BY total_prd_sold DESC) AS 
demand_group FROM top_selling_prd
/*MONTHLY PRODUCT CATEGROY SALES*/
WITH monthly_cat AS
(
SELECT  FORMAT(ord.order_purchase_timestamp,'yyyy-MM') AS order_date,
prd.product_category_name,
COUNT(DISTINCT prd.product_id) AS total_products
FROM orders AS ord JOIN order_items AS orditm 
ON ord.order_id=orditm.order_id
JOIN products AS prd ON prd.product_id=orditm.product_id
WHERE ord.order_status='delivered'
GROUP BY FORMAT(ord.order_purchase_timestamp,'yyyy-MM'),prd.product_category_name
)
SELECT *,DENSE_RANK()OVER(ORDER BY total_products DESC) AS ranking
FROM monthly_cat
/*Product price analysis*/
WITH product_price AS
(SELECT prd.product_category_name,AVG(orditm.price) AS avg_rev,
SUM(orditm.price) AS total_revenue,MAX(orditm.price) AS maximum,
MIN(orditm.price) AS minimum
FROM order_items AS orditm JOIN orders AS ord ON ord.order_id=orditm.order_id
JOIN products AS prd
ON prd.product_id=orditm.product_id
WHERE ord.order_status='delivered' AND prd.product_category_name IS NOT NULL
GROUP BY prd.product_category_name
)

/*TOP SELLING PRODUCTS*/
SELECT TOP(10) *,DENSE_RANK()OVER(ORDER BY total_revenue DESC) AS ranking
FROM product_price
/*Frequently Purchased Together Products*/
WITH frequently AS
(
	SELECT o1.product_id AS p1,o2.product_id AS p2,
	COUNT(DISTINCT o1.order_id) AS total_orders
	FROM order_items AS o1 JOIN order_items AS o2 
	ON o1.order_id=o2.order_id JOIN orders AS ord ON ord.order_id=o2.order_id
	WHERE o1.product_id<o2.product_id AND ord.order_status='delivered'
	GROUP BY o1.product_id ,o2.product_id
)
SELECT*,DENSE_RANK()OVER(ORDER BY total_orders DESC) ranking_of_prod_comb
FROM frequently
/*SALES VOLUME RANK*/
WITH sales_rev_vol AS
(SELECT prd.product_category_name,
COUNT(DISTINCT ord.order_id) AS total_volume,SUM(orditm.price) AS total_revenue,
AVG(orditm.price) AS avg_selling_price
FROM orders AS ord
JOIN order_items AS orditm
ON orditm.order_id=ord.order_id
JOIN products AS prd
ON prd.product_id=orditm.product_id
WHERE ord.order_status='delivered'
GROUP BY prd.product_category_name
)
SELECT*,DENSE_RANK()OVER(ORDER BY total_volume DESC) AS prd_ranks
,DENSE_RANK()OVER(ORDER BY total_revenue DESC) AS rev_ranks FROM sales_rev_vol

/*TOTAL PRODUCT PERFORMANCE SUMMARY*/
WITH product_summary AS
(
    SELECT
        COUNT(DISTINCT orditm.product_id) AS total_products_sold,
        COUNT(orditm.order_item_id) AS total_items_sold,
        SUM(orditm.price) AS total_product_revenue,
        AVG(orditm.price) AS avg_selling_price
    FROM orders AS ord
    JOIN order_items AS orditm
        ON ord.order_id = orditm.order_id
    WHERE ord.order_status = 'delivered'
),
product_performance AS
(
    SELECT
        orditm.product_id,
        COUNT(orditm.order_item_id) AS total_items_sold,
        SUM(orditm.price) AS total_revenue
    FROM orders AS ord
    JOIN order_items AS orditm
        ON ord.order_id = orditm.order_id
    WHERE ord.order_status = 'delivered'
    GROUP BY orditm.product_id
),
top_selling AS
(
    SELECT TOP 1
        product_id,
        total_items_sold
    FROM product_performance
    ORDER BY total_items_sold DESC
),
top_revenue AS
(
    SELECT TOP 1
        product_id,
        total_revenue
    FROM product_performance
    ORDER BY total_revenue DESC
)
SELECT
    ps.total_products_sold,
    ps.total_items_sold,
    ps.total_product_revenue,
    ps.avg_selling_price,
    ts.product_id AS highest_selling_product,
    ts.total_items_sold AS highest_product_sales,
    tr.product_id AS highest_revenue_product,
    tr.total_revenue AS highest_product_revenue
FROM product_summary AS ps
CROSS JOIN top_selling AS ts
CROSS JOIN top_revenue AS tr;

