-- I needed to se the previous payment, and the difference between dates
with purchase_frecuency as ( 
select 
p.customer_id, 
p.payment_id,
p.payment_date,
p.amount, 
lag(p.payment_date) over 
(partition by p.customer_id order by p.payment_date asc,
p.payment_id asc) as previous_payment
from payment p 
)
select 
pf.customer_id, 
pf.payment_id,
pf.payment_date,
pf.amount,
pf.previous_payment,
(pf.payment_date - pf.previous_payment) as date_difference
from purchase_frecuency as pf
where pf.previous_payment is not null
order by pf.customer_id, pf.payment_date, pf.payment_id;
