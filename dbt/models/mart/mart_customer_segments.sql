{{ config(materialized='table') }}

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
    rfm_score,
    rfm_segment
from {{ ref('fact_customer_rfm') }}
