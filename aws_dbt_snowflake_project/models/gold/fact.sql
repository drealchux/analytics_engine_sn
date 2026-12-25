-- Grain: one row per BOOKING_ID.
-- Listing and host attributes are the versions that were valid on BOOKING_DATE.
-- A booking made before the first recorded version uses that first version.

WITH bookings AS (
    SELECT * FROM {{ ref('silver_bookings') }}
),

listings AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY LISTING_ID ORDER BY DBT_VALID_FROM) AS VERSION_NUMBER
    FROM {{ ref('dim_listings') }}
),

hosts AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY HOST_ID ORDER BY DBT_VALID_FROM) AS VERSION_NUMBER
    FROM {{ ref('dim_hosts') }}
)

SELECT
    bookings.BOOKING_ID,
    bookings.LISTING_ID,
    listings.HOST_ID,
    bookings.BOOKING_DATE,
    bookings.TOTAL_AMOUNT,
    bookings.SERVICE_FEE,
    bookings.CLEANING_FEE,
    listings.ACCOMMODATES,
    listings.BEDROOMS,
    listings.BATHROOMS,
    listings.PRICE_PER_NIGHT,
    hosts.IS_SUPERHOST,
    hosts.RESPONSE_RATE
FROM bookings
LEFT JOIN listings
    ON bookings.LISTING_ID = listings.LISTING_ID
    AND (bookings.BOOKING_DATE >= listings.DBT_VALID_FROM OR listings.VERSION_NUMBER = 1)
    AND bookings.BOOKING_DATE < COALESCE(listings.DBT_VALID_TO, TO_DATE('9999-12-31'))
LEFT JOIN hosts
    ON listings.HOST_ID = hosts.HOST_ID
    AND (bookings.BOOKING_DATE >= hosts.DBT_VALID_FROM OR hosts.VERSION_NUMBER = 1)
    AND bookings.BOOKING_DATE < COALESCE(hosts.DBT_VALID_TO, TO_DATE('9999-12-31'))
