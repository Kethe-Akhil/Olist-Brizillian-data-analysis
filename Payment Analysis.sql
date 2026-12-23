USE PRT
/*	Overall Payment Performance*/
WITH pay_perf AS
(SELECT pay.payment_type AS type_o,
SUM(pay.payment_value) AS total_amount,
AVG(pay.payment_value) AS avg_payment,COUNT(pay.payment_type) AS total_pays
FROM payments AS pay
GROUP BY pay.payment_type
)
SELECT*FROM pay_perf
/*Payment Method Contribution*/
WITH pay_contribution AS
(SELECT pay.payment_type AS type_o,
SUM(pay.payment_value) AS total_amount,
AVG(pay.payment_value) AS avg_payment,
COUNT(pay.payment_type) AS total_pays
FROM payments AS pay
GROUP BY pay.payment_type
)
SELECT*,total_amount*100.00/NULLIF(SUM(total_amount)OVER(),0) AS contibution
FROM pay_contribution
/*Installment Behaviour*/
WITH installment_dist AS
(SELECT pay.payment_installments 
AS pay_inst ,COUNT(*) AS counts
FROM payments AS pay
GROUP BY pay.payment_installments
)
SELECT*,DENSE_RANK()OVER(ORDER BY counts DESC) AS ranks
FROM installment_dist
/*payment_value_distibution*/
WITH pay_dist AS
(SELECT MIN(pay.payment_value) AS min_pay,
MAX(pay.payment_value) AS max_pay,
SUM(pay.payment_value) AS total_pay,
AVG(pay.payment_value) AS avg_pay
FROM payments AS pay
)
SELECT*FROM pay_dist
/*Payment_method_order_value*/
WITH avg_payment_methods AS
(SELECT pay.payment_type AS pay_type,
AVG(pay.payment_value) AS avg_pay
FROM payments  AS pay
GROUP BY pay.payment_type
)
SELECT*FROM avg_payment_methods
/*monthly payment type trends*/
WITH monthly_payments AS
(SELECT 
FORMAT(ord.order_purchase_timestamp,'yyyy-MM') AS monthly
,pay.payment_type,
COUNT(pay.payment_type) AS total_payments
FROM orders AS ord 
JOIN 
payments AS pay 
ON pay.order_id=ord.order_id
WHERE ord.order_status='delivered'
GROUP BY FORMAT(ord.order_purchase_timestamp,'yyyy-MM'),pay.payment_type
)
SELECT*,DENSE_RANK()OVER(PARTITION BY monthly 
ORDER BY total_payments DESC) AS ranking FROM monthly_payments
ORDER BY monthly DESC
/*monthly payment trends*/
WITH payment_trends AS
(SELECT FORMAT(ord.order_purchase_timestamp,'yyyy-MM')
AS months,COUNT(pay.payment_type) AS total_payments
FROM orders AS ord
JOIN payments AS pay
ON pay.order_id=ord.order_id
WHERE ord.order_status='delivered'
GROUP BY FORMAT(ord.order_purchase_timestamp,'yyyy-MM')
)
SELECT*FROM payment_trends
ORDER BY total_payments
/*Multiple payment analysis*/
WITH mul_payment AS
(SELECT ord.order_id,COUNT(DISTINCT pay.payment_type) AS total_payments
FROM orders AS ord 
JOIN payments AS pay
ON pay.order_id=ord.order_id
WHERE ord.order_status='delivered'
GROUP BY ord.order_id
)
SELECT*FROM mul_payment
/*payment_summary*/
WITH overall_perf AS
(SELECT pay.payment_type AS pay_method,
SUM(pay.payment_value) AS total_payment
,AVG(pay.payment_value) AS avg_payment,
MAX(pay.payment_value) AS high_pay,
MIN(pay.payment_value) AS low_pay
FROM payments AS pay
GROUP BY pay.payment_type
)
SELECT*FROM overall_perf
/*payment_analysis*/

SELECT
    payment_type,

    CASE
        WHEN payment_installments = 1
            THEN '1 installment'
        WHEN payment_installments BETWEEN 2 AND 6
            THEN '2-6 installments'
        WHEN payment_installments >= 7
            THEN '7+ installments'
    END AS installment_band,

    COUNT(*) AS payment_count

FROM payments

WHERE payment_type <> 'not_defined'
  AND payment_installments > 0

GROUP BY
    payment_type,
    CASE
        WHEN payment_installments = 1
            THEN '1 installment'
        WHEN payment_installments BETWEEN 2 AND 6
            THEN '2-6 installments'
        WHEN payment_installments >= 7
            THEN '7+ installments'
    END

ORDER BY payment_type, installment_band;
