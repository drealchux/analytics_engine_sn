{{ config(materialized='incremental', unique_key='LISTING_ID') }}

SELECT 
    LISTING_ID,
    HOST_ID,
    PROPERTY_TYPE,
    ROOM_TYPE,
    CITY,
    COUNTRY,
    ACCOMMODATES,
    BEDROOMS,
    BATHROOMS,
    PRICE_PER_NIGHT,
    {{ tag('CAST(PRICE_PER_NIGHT AS INT)') }} AS PRICE_PER_NIGHT_TAG,
    CREATED_AT
FROM 
    {{ ref('bronze_listings') }}
-- Bronze keeps every version it receives, so keep only the latest one per key.
QUALIFY ROW_NUMBER() OVER (PARTITION BY LISTING_ID ORDER BY CREATED_AT DESC) = 1
