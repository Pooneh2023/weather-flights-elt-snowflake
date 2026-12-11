-- one row per airport and day, unpacked from the raw JSON (VARIANT)

WITH daily_raw AS (
    SELECT
            r.airport_code,
            r.station_id,
            d.value AS json_data
    FROM {{ source('weather_data', 'weather_daily_raw') }} r,
         LATERAL FLATTEN(input => r.extracted_data:data) d
),

daily_flattened AS (
    SELECT  airport_code,
            station_id,
            json_data:date::DATE   AS date,
            json_data:tavg::FLOAT  AS avg_temp_c,
            json_data:tmin::FLOAT  AS min_temp_c,
            json_data:tmax::FLOAT  AS max_temp_c,
            json_data:prcp::FLOAT  AS precipitation_mm,
            json_data:snow::INT    AS max_snow_mm,
            json_data:wdir::INT    AS avg_wind_direction,
            json_data:wspd::FLOAT  AS avg_wind_speed_kmh,
            json_data:wpgt::FLOAT  AS wind_peakgust_kmh,
            json_data:pres::FLOAT  AS avg_pressure_hpa,
            json_data:tsun::INT    AS sun_minutes
    FROM daily_raw
)

SELECT *
FROM daily_flattened
