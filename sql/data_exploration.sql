/*check if customers appear once*/
select count(*) as total_rows,
       count(distinct customer_id) as distinct_ids
from staging.customers;

/*check for counts, missing values and invalid numbers from other tables */
select 'addresses' as tbl, count(*) as total_rows, count(distinct address_id) as distinct_ids,
        count(*) filter(where address_line is null or trim(address_line) = '') as missing_line,
        count(*) filter(where city is null or trim(city) = '') as missing_city,
        count(*) filter (where postal_code is null or trim(postal_code) = '') as missing_postal
from staging.addresses;

select 'categories' as tbl2, count(*) as total_rows, count(distinct category_id) as distinct_ids,
        count(*) filter(where category_name is null or trim(category_name) = '') as missing_name,
        count(distinct lower(trim(category_name))) as distinct_names
from staging.categories;

select 'products' as tbl3, count(*) as total_rows, count(distinct product_id) as distinct_ids,
        count(distinct sku) as distinct_skus,
        count(*) filter(where sku is null or trim(sku) = '') as missing_sku,
        count(*) filter(where product_name is null or trim(product_name) = '') as missing_prodname,
        count(*) filter (where unit_price <= 0) as bad_price,
        count(*) filter (where cost_price > unit_price) as cost_above_price
from staging.products;

select 'orders' as tbl4, count(*) as total_rows, count(distinct order_id) as distinct_ids,
        count(*) filter(where customer_id is null) as null_customer,
        count(*) filter(where total_amount is null or total_amount <= 0) as bad_total,
        count(*) filter (where order_date > now()) as future_dates,
        min(order_date) as first_order, max(order_date) as last_order
from staging.orders;

select 'order_items' as tbl5, count(*) as total_rows, count(distinct order_item_id) as distinct_ids,
       count(*) filter (where quantity <= 0) as bad_quantity,
       count(*) filter (where unit_price <= 0) as bad_price,
       count(*) filter (where discount_pct < 0 or discount_pct > 100) as bad_discount
from staging.order_items;

select 'payments' as tbl6, count(*) as total_rows, count(distinct payment_id) as distinct_ids,
       count(*) filter (where amount is null or amount <= 0) as bad_amount,
       count(*) filter (where transaction_ref is null or trim(transaction_ref) = '') as missing_ref,
       count(distinct transaction_ref) as distinct_refs
from staging.payments;

/*left join percieved orphaned rows to their parents*/
select 'addresses.customer_id -> customers' as relationship, count(*) as orphans
from staging.addresses a left join staging.customers c on c.customer_id = a.customer_id
where a.customer_id is not null and c.customer_id is null
union all

select 'orders.customer_id -> customers', count(*)
from staging.orders o left join staging.customers c on c.customer_id = o.customer_id
where o.customer_id is not null and c.customer_id is null
union all

select 'orders.shipping_address_id -> addresses', count(*)
from staging.orders o left join staging.addresses a on a.address_id = o.shipping_address_id
where o.shipping_address_id is not null and a.address_id is null
union all

select 'order_items.order_id -> orders', count(*)
from staging.order_items i left join staging.orders o on o.order_id = i.order_id
where i.order_id is not null and o.order_id is null
union all

select 'order_items.product_id -> products', count(*)
from staging.order_items i left join staging.products p on p.product_id = i.product_id
where i.product_id is not null and p.product_id is null
union all

select 'payments.order_id -> orders', count(*)
from staging.payments p left join staging.orders o on o.order_id = p.order_id
where p.order_id is not null and o.order_id is null
union all

select 'products.category_id -> categories', count(*)
from staging.products p left join staging.categories c on c.category_id = p.category_id
where p.category_id is not null and c.category_id is null;
        