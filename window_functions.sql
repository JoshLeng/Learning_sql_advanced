-- Top 2 payments by customer using window functions and cte's
WITH top_amount_by_customer AS (
    SELECT
        p.customer_id,
        p.payment_id,
        p.payment_date,
        p.amount,
        ROW_NUMBER() OVER (
            PARTITION BY p.customer_id 
            ORDER BY p.amount DESC, p.payment_date DESC, p.payment_id DESC
        ) AS rn
    FROM payment p
)
SELECT 
    tc.customer_id,
    tc.payment_id,
    tc.payment_date,
    tc.amount
FROM top_amount_by_customer tc
WHERE tc.rn <= 2
ORDER BY tc.customer_id ASC, tc.amount DESC;
