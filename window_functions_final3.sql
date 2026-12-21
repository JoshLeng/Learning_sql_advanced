--We want to find the top 3 highest-grossing movie categories for each store (store_id). Show the store ID, category name, 
--total cumulative revenue for that category in that store, and its rank (1, 2, or 3)—only returning the top 3 per store.

with total_amount_per_category_store as(
select
i.store_id,
c.name,
sum(p.amount) as total_category
from payment p
join rental r on p.rental_id=r.rental_id 
join inventory i on r.inventory_id = i.inventory_id
join film_category fc on fc.film_id=i.film_id
join category c on fc.category_id = c.category_id
group by i.store_id, fc.category_id,c.name
), top_3_categories as
(
select 
tapc.store_id,
tapc.name,
tapc.total_category,
rank() over (partition by tapc.store_id
order by tapc.total_category desc) as rank_category
from total_amount_per_category_store tapc
)
select 
tc.store_id,
tc.name,
tc.total_category,
tc.rank_category 
from top_3_categories tc	
where tc.rank_category <=3
ORDER BY tc.store_id ASC, tc.rank_category ASC, tc.name ASC;
