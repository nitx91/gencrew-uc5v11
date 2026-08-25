-- Gold fact: fact_pms_extract_log. Grain: one row per pms_extract_log record.
-- Incremental on extracted_at using MERGE.
-- Never delete-and-reload: the house rule forbids DELETE and TRUNCATE.
with s as (

    select * from {{ ref('business_pms_extract_log') }}

)

select
        {{ dbt_utils.generate_surrogate_key(['s.extract_id']) }} as fact_pms_extract_log_key,
        coalesce(dim_hotels.dim_hotels_key, '-1') as dim_hotels_key,
        s.rows_extracted,
        s.extracted_at
from s
    left join {{ ref('dim_hotels') }} as dim_hotels
        on s.hotel_id = dim_hotels.dim_hotels_nk
        and s.extracted_at >= dim_hotels.valid_from and s.extracted_at < dim_hotels.valid_to
    {% if is_incremental() %}
    where s.extracted_at > (select coalesce(max(extracted_at), '1900-01-01') from {{ this }})
    {% endif %}
