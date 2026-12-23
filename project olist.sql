USE prt

/*CUSTOMER_ANALYSIS*/
SELECT COUNT(DISTINCT cust.customer_unique_id) AS 
uniq_cust
FROM olist_customers_dataset cust

/*REPEAT CUSTOMERS*/
WITH cust_orders AS
(
	SELECT cust.customer_unique_id AS customer,
	COUNT(DISTINCT ord.order_id) AS total_orders
	FROM olist_customers_dataset AS cust JOIN orders AS ord
	ON ord.customer_id=cust.customer_id
	GROUP BY cust.customer_unique_id
	),
	repeaters AS 
	(
		SELECT (CASE WHEN total_orders=1 THEN 'not regular'
		WHEN total_orders>=2 THEN 'regular' END)AS customer_type,
		COUNT(*) AS total_customers
		FROM cust_orders
		GROUP BY
		CASE WHEN total_orders=1 THEN 'not regular'
		WHEN total_orders>=2 THEN 'regular' END

	)
	SELECT*FROM repeaters

/*Repeat Purchase Rate.*/
ALTER PROCEDURE repeat_purchase_rate 
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @rate DECIMAL(10,2);
	WITH cust AS
	(SELECT cust.customer_unique_id,COUNT(DISTINCT ord.order_id) AS total_orders
	FROM olist_customers_dataset AS cust
	JOIN orders ord ON ord.customer_id=cust.customer_id
	GROUP BY cust.customer_unique_id)
	SELECT @rate=COUNT(CASE WHEN total_orders>1 THEN 1  END)*100/NULLIF(
	COUNT(*),0)
	FROM cust 
	SELECT @rate AS purchase_rate
	END
GO
EXEC  repeat_purchase_rate
/*CUSTOMER_SEGEMENTATION*/
WITH cust_orders AS
(
	SELECT cust.customer_unique_id AS customer,
	COUNT(DISTINCT ord.order_id) AS total_orders
	FROM olist_customers_dataset AS cust JOIN orders AS ord
	ON ord.customer_id=cust.customer_id
	GROUP BY cust.customer_unique_id
	),
	repeaters AS 
	(
		SELECT (CASE WHEN total_orders=1 THEN 'not regular'
		WHEN total_orders>=2 THEN 'regular' END)AS customer_type,
		COUNT(*) AS total_customers,SUM(total_orders) AS tot
		FROM cust_orders
		GROUP BY
		CASE WHEN total_orders=1 THEN 'not regular'
		WHEN total_orders>=2 THEN 'regular' END)
		SELECT customer_type,tot,total_customers,CAST(tot*100/SUM(tot) OVER() AS DECIMAL(10,3))
		FROM repeaters
/*TOP CUSTOMERS*/
WITH customer_analysis AS
(SELECT TOP 10 cust.customer_unique_id AS customer_id,SUM(orditms.freight_value) AS ship_amount,
COUNT(DISTINCT orditms.order_item_id) AS total_prods,
SUM(orditms.price) AS total_spent,COUNT(DISTINCT ord.order_id) AS total_orders
FROM olist_customers_dataset AS cust JOIN orders AS ord ON ord.customer_id=cust.customer_id
JOIN order_items AS orditms ON orditms.order_id=ord.order_id
WHERE ord.order_status='delivered'
GROUP BY cust.customer_unique_id
ORDER BY SUM(orditms.price) DESC),
ranking AS (
	SELECT customer_id,ship_amount,total_prods,total_spent,total_orders,
	ROW_NUMBER() OVER(ORDER BY total_spent DESC) AS RANKS
	FROM customer_analysis
	)
	SELECT*FROM ranking


WITH customer_avg_spending
AS
(
	SELECT cust.customer_unique_id AS cid,SUM(orditms.price) AS total_revenue,
	CAST(SUM(orditms.price)/NULLIF(COUNT(DISTINCT ord.order_id),0) AS DECIMAL(10,2))AS avg_cust_spending
	,COUNT(DISTINCT ord.order_id) AS total_orders,
	AVG(SUM(orditms.price)) OVER() AS overall
	FROM olist_customers_dataset AS cust JOIN orders AS ord ON ord.customer_id=cust.customer_id
	JOIN order_items AS orditms ON orditms.order_id=ord.order_id
	WHERE ord.order_status='delivered'
	GROUP BY cust.customer_unique_id
	),
	customer_spend_cat AS 
	(
		SELECT cid,avg_cust_spending,total_orders,total_revenue,
		( CASE WHEN overall>avg_cust_spending 
		THEN 'Below_avg' WHEN overall=avg_cust_spending THEN 'Average' 
		ELSE 'above_avg' END) AS cust_category
		FROM customer_avg_spending
	)
	SELECT*FROM customer_spend_cat
	ORDER BY total_orders DESC

/*Purchase Frequency*/
WITH purchase_frequeny AS
(
	SELECT cust.customer_unique_id AS cid,COUNT(DISTINCT ord.order_id) AS total_orders,
	MAX(ord.order_purchase_timestamp) AS recent_ord_date,
	MIN(ord.order_purchase_timestamp) AS first_ord_date
	FROM olist_customers_dataset AS cust 
	JOIN orders AS ord ON ord.customer_id=cust.customer_id
	WHERE ord.order_status='delivered'
	GROUP BY cust.customer_unique_id
),
Gaps AS
(
SELECT cid,total_orders,first_ord_date,recent_ord_date,
DATEDIFF(day,first_ord_date,recent_ord_date) As No_of_days_gaps
FROM purchase_frequeny
),
AveragePurchaseInterval AS (
SELECT cid,total_orders,No_of_days_gaps,first_ord_date,recent_ord_date,
No_of_days_gaps*1.0/NULLIF((total_orders-1),0) AS AvgPI
FROM gaps
)
SELECT*FROM AveragePurchaseInterval
ORDER BY AvgPI DESC

/*CUSTOMER_RETENTION*/
WITH customer_cohort AS
(
    SELECT
        cust.customer_unique_id,
        MIN(DATEFROMPARTS(YEAR(ord.order_purchase_timestamp),
                          MONTH(ord.order_purchase_timestamp), 1)) AS cohort_month
    FROM olist_customers_dataset cust
    JOIN orders ord ON cust.customer_id = ord.customer_id
    WHERE ord.order_status = 'delivered'
    GROUP BY cust.customer_unique_id
),
customer_activity AS
(
    SELECT DISTINCT
        cust.customer_unique_id,
        DATEFROMPARTS(YEAR(ord.order_purchase_timestamp),
                      MONTH(ord.order_purchase_timestamp), 1) AS activity_month
    FROM olist_customers_dataset cust
    JOIN orders ord ON cust.customer_id = ord.customer_id
    WHERE ord.order_status = 'delivered'
),
cohort_size AS
(
    SELECT cohort_month, COUNT(*) AS cohort_size
    FROM customer_cohort
    GROUP BY cohort_month
),
cohort_retention AS
(
    SELECT
        cc.cohort_month,
        ca.activity_month,
        cs.cohort_size,
        COUNT(DISTINCT ca.customer_unique_id) AS active_customers
    FROM customer_cohort cc
    JOIN customer_activity ca
        ON cc.customer_unique_id = ca.customer_unique_id
    JOIN cohort_size cs
        ON cc.cohort_month = cs.cohort_month
    GROUP BY cc.cohort_month, ca.activity_month, cs.cohort_size
)
SELECT
    cohort_month,
    activity_month,
    DATEDIFF(MONTH, cohort_month, activity_month) AS month_index,
    cohort_size,
    active_customers,
    CAST(active_customers * 100.0 / cohort_size AS DECIMAL(10,2)) AS retention_rate
FROM cohort_retention
ORDER BY cohort_month, activity_month;

/*CUSTOMER LIFETIME VALUE*/
	WITH customer_spending	AS
	(SELECT cust.customer_unique_id AS cust_id ,SUM(orditms.price) AS total_spending,
	COUNT(DISTINCT ord.order_id) AS total_orders,MIN(ord.order_purchase_timestamp) AS first_ord,
	MAX(ord.order_purchase_timestamp) AS recent_ord
	FROM olist_customers_dataset AS cust JOIN orders AS ord ON ord.customer_id=cust.customer_id
	JOIN order_items AS orditms ON orditms.order_id=ord.order_id
	WHERE ord.order_status='delivered'
	GROUP BY cust.customer_unique_id
	),
	customer_LV AS 
	(SELECT cust_id,total_spending,total_orders,first_ord,recent_ord,
	total_spending*1.0/NULLIF(total_orders,0) AS avg_order_value
	FROM customer_spending
	)
	SELECT*FROM customer_LV
	ORDER BY CLV DESC


/*RFM*/
WITH RFM AS
(SELECT cust.customer_unique_id AS cid,
MAX(ord.order_purchase_timestamp) AS cust_recent,
(SELECT MAX(ord.order_purchase_timestamp) FROM orders AS ord) AS max_date,
DATEDIFF(day,MAX(ord.order_purchase_timestamp) 
,(SELECT MAX(ord.order_purchase_timestamp) FROM orders AS ord)) AS recency,
COUNT(DISTINCT ord.order_id) AS frequency,SUM(orditms.price) AS monetary
FROM olist_customers_dataset AS cust JOIN 
orders AS ord ON cust.customer_id=ord.customer_id 
JOIN 
order_items AS orditms ON ord.order_id=orditms.order_id
WHERE ord.order_status='delivered'
GROUP BY cust.customer_unique_id
),
RFM_scores AS
(
SELECT cid,cust_recent,max_date,recency,frequency,monetary,
NTILE(5)OVER(ORDER BY recency DESC) AS r_rank,
NTILE(5)OVER(ORDER BY frequency ASC) AS f_rank,
NTILE(5) OVER(ORDER BY monetary ASC) AS m_rank
FROM RFM
),
RFM_score_final AS
(SELECT cid,cust_recent,max_date,recency,frequency,monetary,r_rank,f_rank,m_rank
,r_rank+f_rank+m_rank AS RFM_final_score
FROM RFM_scores 
),
Customer_segment AS(
SELECT
    cid,
    r_rank,
    f_rank,
    m_rank,
    monetary,
    frequency,
    recency,

    CASE
        WHEN r_rank = 5 AND f_rank >= 4 AND m_rank >= 4
            THEN 'Champions'

        WHEN r_rank >= 3 AND f_rank >= 4 AND m_rank >= 3
            THEN 'Loyal Customers'

        WHEN r_rank >= 4 AND f_rank BETWEEN 2 AND 3
             AND m_rank BETWEEN 2 AND 4
            THEN 'Potential Loyalists'

        WHEN r_rank = 5 AND f_rank = 1 AND m_rank <= 3
            THEN 'New Customers'

        WHEN r_rank <= 2 AND f_rank >= 3 AND m_rank >= 3
            THEN 'At Risk'

        WHEN r_rank <= 2 AND f_rank <= 2 AND m_rank <= 2
            THEN 'Hibernating'

        ELSE 'Others'
    END AS customer_segment

FROM RFM_scores)
SELECT SUM(monetary) AS total_collection ,SUM(frequency) AS total_orders,customer_segment
FROM Customer_segment
GROUP BY customer_segment
ORDER BY total_collection DESC


