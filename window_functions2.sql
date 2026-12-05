-- cumulative payments and percentage
with cumulative_payments as(
select
p.customer_id,
p.payment_id,
p.payment_date,
p.amount,
SUM(p.amount) over (partition by p.customer_id 
order by p.payment_date asc, p.payment_id asc
rows between unbounded preceding and current row
)as cumulative_total,

(p.amount/nullif(sum(p.amount) over (partition by p.customer_id),0))*100
as percentage
from payment p
)
select 
cp.customer_id,
cp.payment_id,
cp.payment_date,
cp.amount,
cp.cumulative_total,
round(cp.percentage,2) as percentage
from cumulative_payments cp
where cp.cumulative_total>100
order by cp.customer_id asc, cp.payment_date asc, cp.payment_id asc;







