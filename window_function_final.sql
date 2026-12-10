-- requirements 
--The merchandising team needs a report showing the top 3 most rented films within each category in Pagila, 
-- along with how much each film contributes to its category's total rental volume.
-- Business Rules & Output Contract:
-- Output columns: category_name, film_title, total_rentals, category_rank, category_share_pct.
-- Tie-breaking rule: If multiple films tie in rental count within a category, 
-- they must share the same rank without skipping subsequent rank numbers, and all tied films within the top 3 ranks must be included.
-- Share calculation: category_share_pct must represent the percentage of the entire category's total rentals that this specific film accounts for, rounded to 2 decimal places.
-- Filtering: Return only films in the top 3 ranks of their respective category.
-- Sorting: Order by category_name ASC, category_rank ASC, and film_title ASC
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	-- show the top 3 most rented films by category
	-- and the percentage of contribution by movie to its
	-- category total rental volume
	-- ----- 
	
	with no_rentals_per_film as(
	select 
	f.film_id,
	f.title,
	count(*) as total_rentals,
	c.category_id,
	c.name
	from film f join inventory i on f.film_id = i.film_id
	join rental r on i.inventory_id = r.inventory_id
	join film_category fc on f.film_id = fc.film_id
	join category c on fc.category_id = c.category_id
	group by f.film_id,c.category_id 
	-- 1 row represents 1 film with the total rentals
	-- 10, 235
	),
	---------------------------------------------
	top_3_most_rented_per_category as(
	select
	rpf.film_id,
	rpf.title,
	rpf.total_rentals,
	rpf.name,
	dense_rank() over (partition by rpf.category_id 
	order by rpf.total_rentals desc) as category_rank,
	(rpf.total_rentals *100/sum(rpf.total_rentals ) over 
	(partition by rpf.category_id)) as category_share_pct
	from no_rentals_per_film rpf
	-- 1 row represent top films per category 
	-- 10, "MOVIE", 20, 1, x%
	)
	select 
	mrpc.name as category_name, 
	mrpc.title as film_title, 
	mrpc.total_rentals, 
	mrpc.category_rank, 
	round(mrpc.category_share_pct,2) as category_share_pct
	from top_3_most_rented_per_category mrpc
	where mrpc.category_rank<=3
	ORDER BY category_name ASC, category_rank ASC, film_title ASC;
