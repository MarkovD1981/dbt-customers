select
    customer_id,
    rfm_segment
from {{ ref('fact_customer_rfm') }}
where rfm_segment not in ('champions', 'loyal', 'potential', 'at_risk', 'lost')
