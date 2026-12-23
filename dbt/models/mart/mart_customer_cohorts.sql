{{ config(materialized='table') }}

with first_orders as (
    select
        customer_id,
        min(order_date::date) as first_order_date
    from {{ ref('stg_orders') }}
    where status not in ('cancelled', 'returned')
    group by 1
),

cohorts as (
    select
        customer_id,
        to_char(first_order_date, 'YYYY-MM') as cohort_month
    from first_orders
),

orders as (
    select
        o.customer_id,
        to_char(o.order_date, 'YYYY-MM') as order_month
    from {{ ref('stg_orders') }} o
    where o.status not in ('cancelled', 'returned')
)

select
    c.cohort_month,
    o.order_month,
    count(distinct o.customer_id) as customers_count
from cohorts c
join orders o on c.customer_id = o.customer_id
group by 1, 2
