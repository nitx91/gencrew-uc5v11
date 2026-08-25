-- Kpi: RevPAR
-- Revenue per available room night (= ADR x Occupancy)
-- numerator   : sum(room_revenue)
-- denominator : sum(rooms_available)
-- grain       : date_trunc('month', business_date)
-- source      : mapping sheet

select
        date_trunc('month', f.business_date) as business_date_month,
        sum(f.room_revenue) / nullif(sum(f.rooms_available), 0) as revpar
from {{ ref('fact_daily_hotel_performance') }} as f
    group by 1
