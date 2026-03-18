CREATE SCHEMA IF NOT EXISTS `project-dc30dd84-3abc-41bc-9f3.movielens_bronze`;

CREATE OR REPLACE EXTERNAL TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.movies_raw`
(
  movieId STRING,
  title STRING,
  genres STRING
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://desafio_dpt/bronze/movies_raw.csv'],
  skip_leading_rows = 1,
  field_delimiter = ',',
  encoding = 'UTF-8'
);

CREATE OR REPLACE EXTERNAL TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.user_rating_history_raw`
(
  userId STRING,
  movieId STRING,
  rating STRING,
  timestamp STRING
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://desafio_dpt/bronze/user_rating_history_raw.csv'],
  skip_leading_rows = 1,
  field_delimiter = ',',
  encoding = 'UTF-8'
);

CREATE OR REPLACE EXTERNAL TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.belief_data_raw`
(
  userId STRING,
  movieId STRING,
  isSeen STRING,
  watchDate STRING,
  userElicitRating STRING,
  userPredictRating STRING,
  userCertainty STRING,
  tstamp STRING,
  month_idx STRING,
  source STRING,
  systemPredictRating STRING
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://desafio_dpt/bronze/belief_data_raw.csv'],
  skip_leading_rows = 1,
  field_delimiter = ',',
  encoding = 'UTF-8'
);

CREATE OR REPLACE EXTERNAL TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_bronze.user_recommendation_history_raw`
(
  userId STRING,
  tstamp STRING,
  movieId STRING,
  predictedRating STRING
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://desafio_dpt/bronze/user_recommendation_history_raw.csv'],
  skip_leading_rows = 1,
  field_delimiter = ',',
  encoding = 'UTF-8'
);
