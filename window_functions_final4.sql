--For each store (store_id) and month, we want to see how much revenue it brought in that month (monthly_revenue) 
--and its running total up to that point within the same store (running_total_revenue). We also need each store's all-time revenue 
--(store_total_revenue) so the final SELECT can show what share of the total each month makes up

with revenue_by_store_month as (
select
i.store_id,
date_trunc('month',p.payment_date)::date as month,
sum(p.amount)as revenue_month
from
payment p join rental r on p.rental_id=r.rental_id 
join inventory i on r.inventory_id = i.inventory_id
group by i.store_id,month
), cumulative_month_revenue as (
select
rsm.store_id,
rsm.month,
rsm.revenue_month,
sum(rsm.revenue_month) over (partition by rsm.store_id 
order by rsm.month asc
rows between unbounded preceding and current row) as cumulative_revenue,
sum(rsm.revenue_month) over (partition by rsm.store_id) as store_revenue
from 
revenue_by_store_month rsm
)
select
cmr.store_id,
cmr.month,
cmr.revenue_month,
cmr.cumulative_revenue,
cmr.store_revenue,
round((cmr.revenue_month/nullif(cmr.store_revenue ,0))*100,2) as month_revenue_pct
from
cumulative_month_revenue cmr
order by cmr.store_id asc, cmr.month asc;
