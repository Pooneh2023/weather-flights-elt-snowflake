-- daily weather with calendar features and season

WITH daily_data AS (
    SELECT *
    FROM {{ ref('staging_weather_daily') }}
),

add_features AS (
    SELECT *
        , DAY(date)              AS date_day
        , MONTH(date)            AS date_month
        , YEAR(date)             AS date_year
        , WEEKISO(date)          AS cw
        , TO_CHAR(date, 'MMMM')  AS month_name
        , DAYNAME(date)          AS weekday
    FROM daily_data
),

add_more_features AS (
    SELECT *
        , (CASE
            WHEN date_month IN (12, 1, 2)  THEN 'winter'
            WHEN date_month IN (3, 4, 5)   THEN 'spring'
            WHEN date_month IN (6, 7, 8)   THEN 'summer'
            WHEN date_month IN (9, 10, 11) THEN 'autumn'
        END) AS season
    FROM add_features
)

SELECT *
FROM add_more_features
ORDER BY date
