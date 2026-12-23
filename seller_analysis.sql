/*OVER ALL SELLER_PERFORMANCE*/
WITH seller_perfom AS
(SELECT slr.seller_id,COUNT(DISTINCT ord.order_id) AS total_orders,
COUNT(orditm.order_item_id) AS total_items_sold,
COUNT(DISTINCT orditm.product_id) AS unique_products_sold,
SUM(orditm.price) AS total_revenue,AVG(orditm.price) AS  avg_item_price
FROM orders AS ord JOIN
order_items AS orditm ON orditm.order_id=ord.order_id
JOIN sellers AS slr ON slr.seller_id=orditm.seller_id
WHERE ord.order_status='delivered'
GROUP BY slr.seller_id
)
SELECT*FROM seller_perfom

/*Top Revenue-Generating Sellers.*/
WITH top_rev_sellers AS 
(SELECT slr.seller_id,SUM(orditm.price) AS total_rev
FROM sellers AS slr JOIN order_items AS orditm 
ON slr.seller_id=orditm.seller_id JOIN orders AS ord
ON ord.order_id=orditm.order_id
WHERE ord.order_status='delivered'
GROUP BY slr.seller_id
)
--SELECT*,DENSE_RANK()OVER(ORDER BY total_rev DESC) AS sellers_Ranking
--FROM top_rev_sellers
/*Seller Sales Contribution*/
SELECT*,total_rev*100.0/NULLIF(SUM(total_rev)OVER(),0) AS slr_contribution
FROM top_rev_sellers
/*TOTAL CONTRIBUTION TO THE DELIVERED ORDERS*/
WITH slr_ord_contri AS
(SELECT slr.seller_id,COUNT(DISTINCT ord.order_id) AS total_ords
FROM orders AS ord JOIN order_items AS orditm ON orditm.order_id=ord.order_id
JOIN sellers AS slr ON slr.seller_id=orditm.seller_id
WHERE ord.order_status='delivered'
GROUP BY slr.seller_id
)
SELECT*,total_ords*100.0/NULLIF(SUM(total_ords)OVER(),0) AS contibution
FROM slr_ord_contri
/*Seller Revenue vs Order Volume*/
WITH Seller_Revenue AS
( SELECT slr.seller_id,COUNT(DISTINCT ord.order_id) AS total_orders,
SUM(orditm.price) AS total_revenue,SUM(orditm.price) * 1.0 /
NULLIF(COUNT(DISTINCT ord.order_id), 0) AS avg_revenue_per_order
FROM orders AS ord JOIN order_items AS orditm
ON orditm.order_id=ord.order_id
JOIN sellers AS slr ON slr.seller_id=orditm.seller_id
WHERE ord.order_status='delivered'
GROUP BY slr.seller_id
)
SELECT*,DENSE_RANK()OVER(ORDER BY total_revenue DESC) AS rev_Rank,
DENSE_RANK()OVER(ORDER BY total_orders) AS ord_Rank
FROM Seller_Revenue

/*SELLERS GEGRAPHIC PERFORMANCE*/
WITH geo_slr_performance AS
(SELECT slr.seller_state,SUM(orditm.price) AS total_rev_gen,
COUNT(DISTINCT slr.seller_id) AS no_of_sellers,
COUNT(DISTINCT ord.order_id) AS no_of_orders FROM orders AS ord
JOIN order_items AS orditm ON orditm.order_id=ord.order_id
JOIN sellers AS slr ON slr.seller_id=orditm.seller_id
WHERE ord.order_status='delivered'
GROUP BY slr.seller_state
)
SELECT*FROM geo_slr_performance
/*Seller Delivery Performance*/
WITH slr_del_pf AS (
    SELECT orditm.seller_id,
        CASE 
            WHEN CAST(orditm.shipping_limit_date AS DATE) 
			< CAST(ord.order_delivered_carrier_date AS DATE) 
            THEN 'before' 
            WHEN  CAST(orditm.shipping_limit_date AS DATE) 
			=CAST(ord.order_delivered_carrier_date AS DATE)
			THEN 'on date'
			ELSE 'out_of_date'
        END AS delivery_status,
        COUNT(*) AS order_count
    FROM orders AS ord
    JOIN order_items AS orditm 
        ON orditm.order_id = ord.order_id
	WHERE ord.order_status='delivered'
    GROUP BY 
        CASE 
            WHEN CAST(orditm.shipping_limit_date AS DATE) 
			< CAST(ord.order_delivered_carrier_date AS DATE) 
            THEN 'before' 
            WHEN  CAST(orditm.shipping_limit_date AS DATE) 
			=CAST(ord.order_delivered_carrier_date AS DATE)
			THEN 'on date'
			ELSE 'out_of_date'
        END,orditm.seller_id
)
SELECT * FROM slr_del_pf
ORDER BY seller_id 
/*orders canceled becuase of the shipping limit date*/
WITH order_can AS
(SELECT orditm.seller_id,COUNT(CASE WHEN CAST(orditm.shipping_limit_date AS DATE)>
CAST(ord.order_delivered_carrier_date AS DATE) THEN 1 END) AS no_of_out_date
FROM orders AS ord JOIN order_items AS 
orditm ON orditm.order_id=ord.order_id
WHERE ord.order_status='canceled'
GROUP BY orditm.seller_id
)
SELECT*FROM order_can
WHERE no_of_out_date>=1

/*Seller Performance Summary*/
WITH seller_summary AS
(
    SELECT
        slr.seller_id,
        COUNT(DISTINCT ord.order_id) AS total_orders,
        COUNT(orditm.order_item_id) AS total_items_sold,
        SUM(orditm.price) AS total_revenue,
        AVG(orditm.price) AS avg_item_price
    FROM orders AS ord
    JOIN order_items AS orditm
        ON ord.order_id = orditm.order_id
    JOIN sellers AS slr
        ON slr.seller_id = orditm.seller_id
    WHERE ord.order_status = 'delivered'
    GROUP BY slr.seller_id
)
SELECT
    *,
    DENSE_RANK() OVER(
        ORDER BY total_revenue DESC
    ) AS revenue_rank,
    DENSE_RANK() OVER(
        ORDER BY total_orders DESC
    ) AS order_volume_rank
FROM seller_summary
ORDER BY revenue_rank;
