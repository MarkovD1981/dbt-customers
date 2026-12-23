{{ config(materialized='table') }}

with rfm_raw as (
    select
        c.customer_id,
        c.customer_type,
        c.name                                                       as customer_name,
        current_date - max(o.order_date)::date                       as recency_days,
        count(distinct o.order_id)                                   as frequency,
        coalesce(sum(o.total_amount), 0)                             as monetary
    from {{ ref('stg_customers') }} c
    left join {{ ref('stg_orders') }} o
        on c.customer_id = o.customer_id
        and o.status not in ('cancelled', 'returned')
    group by 1, 2, 3
),

rfm_scored as (
    select
        *,
        ntile(5) over (order by recency_days desc)  as r_score,
        ntile(5) over (order by frequency asc)      as f_score,
        ntile(5) over (order by monetary asc)       as m_score
    from rfm_raw
)

select
    customer_id,
    customer_type,
    customer_name,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) as rfm_score,
    case
        when (r_score + f_score + m_score) >= 13 then 'champions'
        when (r_score + f_score + m_score) >= 10 then 'loyal'
        when (r_score + f_score + m_score) >= 7  then 'potential'
        when (r_score + f_score + m_score) >= 5  then 'at_risk'
        else 'lost'
    end as rfm_segment
from rfm_scored
