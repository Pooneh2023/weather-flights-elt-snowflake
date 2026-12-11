-- one row per airport and hour, unpacked from the raw JSON (VARIANT)

WITH hourly_raw AS (
    SELECT
            r.airport_code,
            r.station_id,
            h.value AS json_data
    FROM {{ source('weather_data', 'weather_hourly_raw') }} r,
         LATERAL FLATTEN(input => r.extracted_data:data) h
),

hourly_data AS (
    SELECT
            airport_code,
            station_id,
            json_data:time::TIMESTAMP_NTZ AS timestamp,
            json_data:temp::FLOAT         AS temp_c,
            json_data:dwpt::FLOAT         AS dewpoint_c,
            json_data:rhum::FLOAT         AS humidity_perc,
            json_data:prcp::FLOAT         AS precipitation_mm,
            json_data:snow::INT           AS snow_mm,
            json_data:wdir::INT           AS wind_direction,
            json_data:wspd::FLOAT         AS wind_speed_kmh,
            json_data:wpgt::FLOAT         AS wind_peakgust_kmh,
            json_data:pres::FLOAT         AS pressure_hpa,
            json_data:tsun::INT           AS sun_minutes,
            json_data:coco::INT           AS condition_code
    FROM hourly_raw
)

SELECT *
FROM hourly_data
