


DROP VIEW IF EXISTS temp.sta3732_analysis;
DROP VIEW IF EXISTS temp.sta3732_outdoor;
DROP VIEW IF EXISTS temp.sta3732_games;


CREATE TEMP VIEW sta3732_games AS
SELECT
    game_id,
    gameday,
    CAST(NULLIF(TRIM(season), '') AS INTEGER) AS season,
    roof,
    CAST(NULLIF(TRIM(home_score), '') AS REAL) AS home_score,
    CAST(NULLIF(TRIM(away_score), '') AS REAL) AS away_score,
    CAST(NULLIF(TRIM(temp), '') AS REAL) AS temp_f,
    CAST(NULLIF(TRIM(wind), '') AS REAL) AS wind_mph
FROM nfl_games;

-- Keep outdoor games with both final scores.
CREATE TEMP VIEW sta3732_outdoor AS
SELECT *
FROM sta3732_games
WHERE roof = 'outdoors'
  AND home_score IS NOT NULL
  AND away_score IS NOT NULL;

-- Keep games with recorded weather and create the groups used in the report.
CREATE TEMP VIEW sta3732_analysis AS
SELECT
    *,
    home_score + away_score AS total_points,
    CASE
        WHEN season <= 2012 THEN '1999-2012'
        ELSE '2013-2026'
    END AS season_group,
    CASE
        WHEN temp_f < 45 THEN 1
        WHEN temp_f < 75 THEN 2
        ELSE 3
    END AS temp_band,
    CASE
        WHEN wind_mph < 5 THEN 1
        WHEN wind_mph < 10 THEN 2
        WHEN wind_mph < 15 THEN 3
        WHEN wind_mph < 20 THEN 4
        ELSE 5
    END AS wind_band,
    CASE WHEN wind_mph >= 15 THEN 1 ELSE 0 END AS high_wind
FROM sta3732_outdoor
WHERE season IS NOT NULL
  AND temp_f IS NOT NULL
  AND wind_mph IS NOT NULL;

-- Check the original file size and look for duplicate game IDs.
SELECT
    COUNT(*) AS original_rows,
    COUNT(*) - COUNT(DISTINCT game_id) AS duplicate_game_ids
FROM sta3732_games;

-- Check how many completed outdoor games are missing weather data.
SELECT
    COUNT(*) AS completed_outdoor_games,
    SUM(temp_f IS NULL) AS missing_temperature,
    SUM(wind_mph IS NULL) AS missing_wind,
    SUM(temp_f IS NULL AND wind_mph IS NULL) AS missing_both
FROM sta3732_outdoor;

-- Check the final sample size and date range.
SELECT
    COUNT(*) AS analyzed_games,
    MIN(gameday) AS first_game,
    MAX(gameday) AS last_game
FROM sta3732_analysis;

-- Compare overall scoring below 15 mph and at 15 mph or higher.
SELECT
    SUM(high_wind = 0) AS lower_wind_games,
    SUM(high_wind = 1) AS higher_wind_games,
    ROUND(AVG(CASE WHEN high_wind = 0 THEN total_points END), 2)
        AS lower_wind_avg,
    ROUND(AVG(CASE WHEN high_wind = 1 THEN total_points END), 2)
        AS higher_wind_avg,
    ROUND(
        AVG(CASE WHEN high_wind = 0 THEN total_points END)
        - AVG(CASE WHEN high_wind = 1 THEN total_points END),
        2
    ) AS scoring_gap
FROM sta3732_analysis;

-- Reproduce the five wind-band averages shown in Figure 1.
SELECT
    CASE wind_band
        WHEN 1 THEN '0-4 mph'
        WHEN 2 THEN '5-9 mph'
        WHEN 3 THEN '10-14 mph'
        WHEN 4 THEN '15-19 mph'
        ELSE '20+ mph'
    END AS wind_group,
    COUNT(*) AS games,
    ROUND(AVG(total_points), 2) AS mean_combined_points
FROM sta3732_analysis
GROUP BY wind_band
ORDER BY wind_band;

-- Reproduce Table 1 and the separate comparisons by season era.
WITH grouped_games AS (
    SELECT
        'All seasons' AS season_group, temp_band, high_wind, total_points
    FROM sta3732_analysis

    UNION ALL

    SELECT
        season_group, temp_band, high_wind, total_points
    FROM sta3732_analysis
)
SELECT
    season_group,
    CASE temp_band
        WHEN 1 THEN 'Below 45 F'
        WHEN 2 THEN '45-74 F'
        ELSE '75 F or higher'
    END AS temp_group,
    SUM(high_wind = 0) AS lower_wind_games,
    SUM(high_wind = 1) AS higher_wind_games,
    ROUND(AVG(CASE WHEN high_wind = 0 THEN total_points END), 2)
        AS lower_wind_avg,
    ROUND(AVG(CASE WHEN high_wind = 1 THEN total_points END), 2)
        AS higher_wind_avg,
    ROUND(
        AVG(CASE WHEN high_wind = 0 THEN total_points END)
        - AVG(CASE WHEN high_wind = 1 THEN total_points END),
        2
    ) AS scoring_gap
FROM grouped_games
GROUP BY season_group, temp_band
ORDER BY (season_group = 'All seasons') DESC, season_group, temp_band;