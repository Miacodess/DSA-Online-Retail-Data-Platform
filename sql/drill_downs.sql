/*drill-downs of tables with messy data*/
select 'orders' as tbl7, 
        count(*) filter (where total_amount is null) as null_total,
        count(*) filter (where total_amount = 0) as zero_total,
        count(*) filter (where total_amount < 0) as negative_total
from staging.orders;

select order_id, customer_id, shipping_address_id, order_date
from staging.orders
where order_date > now() 
order by order_date asc;


select order_id,order_item_id, product_id, quantity, unit_price
from staging.order_items
where quantity <= 0;

select payment_status, count(*) as missing_ref_payments
from staging.payments
where transaction_ref is null or trim(transaction_ref) =''
group by payment_status
order by missing_ref_payments desc;

select payment_id, order_id, amount, payment_status, paid_at
from staging.payments
where transaction_ref is null or trim(transaction_ref) = ''
order by payment_id asc;

select count(*) as total_rows,
       count(postal_code) as non_null_postal,
       count(*) filter (where postal_code is null) as null_postal,
       count(*) filter (where trim(postal_code) = '') as blank_postal
from staging.addresses;

select min(discount_pct) as lowest_discount,
       max(discount_pct) as highest_discount
from staging.order_items;

/* check which references repeat*/
select transaction_ref, count(*) as times_used
from staging.payments
where transaction_ref is not null and trim(transaction_ref) <> ''
group by transaction_ref
having count(*) > 1
order by times_used desc, transaction_ref;

select transaction_ref, payment_id, order_id, amount, payment_status, paid_at
from staging.payments
where transaction_ref in (
    select transaction_ref
    from staging.payments
    where transaction_ref is not null and trim(transaction_ref) <> ''
    group by transaction_ref
    having count(*) > 1
)
order by transaction_ref, payment_id;

select count(*) filter (where transaction_ref is null) as null_ref,
       count(*) filter (where trim(transaction_ref) = '') as blank_ref
from staging.payments;

select o.order_id, o.status, o.total_amount,
       count(i.order_item_id) as n_items,
       sum(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)) as items_total
from staging.orders o
left join staging.order_items i on i.order_id = o.order_id
where o.total_amount <= 0
group by o.order_id, o.status, o.total_amount
order by o.order_id;

/* Text variant analysis on different tables*/
select count(distinct status) as as_written,
       count(distinct lower(trim(status))) as normalised,
       count(*) filter (where status <> lower(status)) as has_capitals,
       count(*) filter (where status <> trim(status)) as has_extra_spaces
from staging.orders;

select count(distinct payment_status) as status_written,
       count(distinct lower(trim(payment_status))) as status_normalised,
       count(distinct payment_method) as method_written,
       count(distinct lower(trim(payment_method))) as method_normalised
from staging.payments;

select count(distinct address_type) as type_written,
    count(distinct lower(trim(address_type))) as type_normalised,
    count(distinct country) as country_written,
    count(distinct lower(trim(country))) as country_normalised,
    count(distinct state) as state_written,
    count(distinct lower(trim(state))) as state_normalised,
    count(distinct city) as city_written,
    count(distinct lower(trim(city))) as city_normalised
from staging.addresses;

select status, count(*) as times_used
from staging.orders
group by status
order by status;