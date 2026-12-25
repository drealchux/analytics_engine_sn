-- The fact table must hold the same bookings and revenue as silver_bookings.
-- Returns a row (and fails) if joins add, drop or double count bookings.

WITH source_totals AS (
    SELECT COUNT(*) AS BOOKINGS, COALESCE(SUM(TOTAL_AMOUNT), 0) AS REVENUE
    FROM {{ ref('silver_bookings') }}
),

fact_totals AS (
    SELECT COUNT(*) AS BOOKINGS, COALESCE(SUM(TOTAL_AMOUNT), 0) AS REVENUE
    FROM {{ ref('fact') }}
)

SELECT
    source_totals.BOOKINGS AS SOURCE_BOOKINGS,
    fact_totals.BOOKINGS AS FACT_BOOKINGS,
    source_totals.REVENUE AS SOURCE_REVENUE,
    fact_totals.REVENUE AS FACT_REVENUE
FROM source_totals
CROSS JOIN fact_totals
WHERE source_totals.BOOKINGS <> fact_totals.BOOKINGS
    OR source_totals.REVENUE <> fact_totals.REVENUE
