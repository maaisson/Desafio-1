CREATE SCHEMA IF NOT EXISTS `project-dc30dd84-3abc-41bc-9f3.movielens_silver`;

CREATE OR REPLACE TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_silver.stg_movies` AS
SELECT
  SAFE_CAST(movieId AS INT64) AS movie_id,
  TRIM(REGEXP_REPLACE(title, r' \(\d{4}\)$', '')) AS title,
  SAFE_CAST(REGEXP_EXTRACT(title, r'\((\d{4})\)$') AS INT64) AS release_year,
  genres
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.movies_raw`
WHERE SAFE_CAST(movieId AS INT64) IS NOT NULL;

CREATE OR REPLACE TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_silver.stg_user_rating_history` AS
SELECT
  SAFE_CAST(userId AS INT64) AS user_id,
  SAFE_CAST(movieId AS INT64) AS movie_id,
  SAFE_CAST(rating AS FLOAT64) AS rating,
  SAFE_CAST(timestamp AS TIMESTAMP) AS rating_timestamp
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.user_rating_history_raw`
WHERE SAFE_CAST(userId AS INT64) IS NOT NULL
  AND SAFE_CAST(movieId AS INT64) IS NOT NULL
  AND SAFE_CAST(rating AS FLOAT64) IS NOT NULL
  AND SAFE_CAST(timestamp AS TIMESTAMP) IS NOT NULL;

CREATE OR REPLACE TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_silver.stg_belief_data` AS
SELECT
  SAFE_CAST(userId AS INT64) AS user_id,
  SAFE_CAST(movieId AS INT64) AS movie_id,
  SAFE_CAST(isSeen AS INT64) AS is_seen,
  CASE
    WHEN NULLIF(watchDate, '') IS NULL THEN NULL
    ELSE SAFE_CAST(watchDate AS TIMESTAMP)
  END AS watch_date,
  SAFE_CAST(NULLIF(userElicitRating, '-1') AS FLOAT64) AS user_elicit_rating,
  SAFE_CAST(NULLIF(userPredictRating, '-1') AS FLOAT64) AS user_predict_rating,
  SAFE_CAST(NULLIF(userCertainty, '-1') AS INT64) AS user_certainty,
  SAFE_CAST(tstamp AS TIMESTAMP) AS event_timestamp,
  SAFE_CAST(month_idx AS INT64) AS month_idx,
  SAFE_CAST(source AS INT64) AS source,
  SAFE_CAST(systemPredictRating AS FLOAT64) AS system_predict_rating
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.belief_data_raw`
WHERE SAFE_CAST(userId AS INT64) IS NOT NULL
  AND SAFE_CAST(movieId AS INT64) IS NOT NULL
  AND SAFE_CAST(isSeen AS INT64) IS NOT NULL
  AND SAFE_CAST(tstamp AS TIMESTAMP) IS NOT NULL;

CREATE OR REPLACE TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_silver.stg_user_recommendations` AS
SELECT
  SAFE_CAST(userId AS INT64) AS user_id,
  SAFE_CAST(movieId AS INT64) AS movie_id,
  TIMESTAMP_SECONDS(SAFE_CAST(tstamp AS INT64)) AS recommendation_timestamp,
  SAFE_CAST(predictedRating AS FLOAT64) AS predicted_rating
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.user_recommendation_history_raw`
WHERE SAFE_CAST(userId AS INT64) IS NOT NULL
  AND SAFE_CAST(movieId AS INT64) IS NOT NULL
  AND SAFE_CAST(tstamp AS INT64) IS NOT NULL
  AND SAFE_CAST(predictedRating AS FLOAT64) IS NOT NULL;
