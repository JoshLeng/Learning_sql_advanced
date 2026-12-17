--Context:The finance leadership team wants to track monthly revenue performance across stores in Pagila 
--and see how each store's revenue grew or declined compared to its immediately preceding active month.Architecture
--Business Rules & Output Contract:Output columns: store_id, revenue_month, monthly_revenue, prev_month_revenue, mom_growth_pct.Time granularity: 
--revenue_month must represent the first day of the payment month as a DATE (e.g., 2007-02-01), based on payment.payment_date.Store attribution:
--Link each payment to its store via the rental's inventory item (payment $\rightarrow$ rental $\rightarrow$ inventory).Growth calculation:
--mom_growth_pct must calculate the percentage change from prev_month_revenue to monthly_revenue, rounded to 2 decimal places. 
--For a store's very first active month (where there is no previous month), both prev_month_revenue and mom_growth_pct must be NULL.Formatting:
--Round monthly_revenue and prev_month_revenue to 2 decimal places.Sorting: Order by store_id ASC, revenue_month ASC.
with group_by_store_and_month as(
select
i.store_id,
date_trunc('month',p.payment_date)::date as revenue_month,	
sum(p.amount) as monthly_revenue
from payment p
join rental r on p.rental_id=r.rental_id
join inventory i on r.inventory_id = i.inventory_id
group by i.store_id, revenue_month
-- 1 row represents 1 store, 1 month, its monthly revenue
-- each store, each month
), 
previous_revenue as(
select
gsm.store_id,
gsm.revenue_month,
gsm.monthly_revenue,
lag(gsm.monthly_revenue) over
(partition by gsm.store_id order by gsm.revenue_month asc)
as prev_month_revenue
from group_by_store_and_month gsm
)
  
select
pr.store_id,
pr.revenue_month,
pr.monthly_revenue,
pr.prev_month_revenue,
round(((pr.monthly_revenue-pr.prev_month_revenue)
/nullif(pr.prev_month_revenue,0))*100,2) as mom_growth_percentage
from previous_revenue pr
order by pr.store_id asc, pr.revenue_month asc



