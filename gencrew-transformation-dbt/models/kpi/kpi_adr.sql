-- Kpi: ADR
-- Average Daily Rate: room revenue per room night sold
-- numerator   : sum(room_revenue)
-- denominator : sum(rooms_sold)
-- grain       : date_trunc('month', business_date)
-- source      : mapping sheet

select
        date_trunc('month', f.business_date) as business_date_month,
        sum(f.room_revenue) / nullif(sum(f.rooms_sold), 0) as adr
from {{ ref('fact_daily_hotel_performance') }} as f
    group by 1
