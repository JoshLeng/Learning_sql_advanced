-- Monthly revenue per store in Pagila shows sharp spikes and drops. For each store (store_id) and each month, 
-- we want to see its monthly_revenue alongside its 3-month moving average (moving_avg_3m), 
--which includes the current month and the two preceding months within the same store. Additionally,
-- we want the final SELECT statement to display the dollar difference between the monthly revenue and this moving average (diff_vs_avg),
--rounding all calculations to two decimal places.

with monthly_revenue_by_store_month as (
select
i.store_id,
date_trunc('month', p.payment_date)::date as revenue_month,
sum(p.amount) as monthly_revenue
from payment p join
rental r on p.rental_id=r.rental_id join
inventory i on r.inventory_id=i.inventory_id
group by i.store_id, revenue_month
), three_months_average as(
select 
mrs.store_id,
mrs.revenue_month,
mrs.monthly_revenue,
avg(mrs.monthly_revenue) over (partition by mrs.store_id
order by mrs.revenue_month asc
rows between 2 preceding and current row
)as moving_avg_3m
from monthly_revenue_by_store_month mrs
)
select
tma.store_id,
tma.revenue_month,
tma.monthly_revenue,
round(tma.moving_avg_3m,2),
round((tma.monthly_revenue-tma.moving_avg_3m),2) as diff_vs_avg
from
three_months_average tma
order by tma.store_id asc, tma.revenue_month asc;
