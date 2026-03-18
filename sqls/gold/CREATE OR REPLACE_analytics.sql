CREATE SCHEMA IF NOT EXISTS `project-dc30dd84-3abc-41bc-9f3.movielens_analytics`;

CREATE OR REPLACE TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.dim_movies` AS
SELECT
  movie_id,
  title,
  release_year,
  genres
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_silver.stg_movies`;

CREATE OR REPLACE TABLE `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings` AS
SELECT
  user_id,
  movie_id,
  rating AS nota_real,
  rating_timestamp AS data_avaliacao
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_silver.stg_user_rating_history`;

CREATE OR REPLACE VIEW `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_movie_kpis` AS
SELECT
  d.movie_id,
  d.title,
  d.genres,
  d.release_year,
  ROUND(AVG(f.nota_real), 2) AS nota_media,
  COUNT(*) AS total_avaliacoes,
  COUNT(DISTINCT f.user_id) AS total_usuarios
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings` f
JOIN `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.dim_movies` d
  ON f.movie_id = d.movie_id
GROUP BY 1, 2, 3, 4;

CREATE OR REPLACE VIEW `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_main_dashboard_kpis` AS
SELECT
  COUNT(*) AS total_avaliacoes,
  COUNT(DISTINCT user_id) AS total_usuarios,
  COUNT(DISTINCT movie_id) AS total_filmes_avaliados,
  ROUND(AVG(nota_real), 2) AS media_global_notas
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings`;

CREATE OR REPLACE VIEW `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_user_activity` AS
SELECT
  user_id,
  COUNT(*) AS total_avaliacoes,
  ROUND(AVG(nota_real), 2) AS nota_media_dada,
  MAX(data_avaliacao) AS ultima_atividade,
  CASE
    WHEN COUNT(*) > 1000 THEN 'Super Crítico'
    WHEN COUNT(*) BETWEEN 200 AND 1000 THEN 'Entusiasta'
    ELSE 'Casual'
  END AS perfil_usuario
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings`
GROUP BY 1;

CREATE OR REPLACE VIEW `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_ratings_heatmap` AS
SELECT
  EXTRACT(DAYOFWEEK FROM data_avaliacao) AS dia_semana_num,
  FORMAT_TIMESTAMP('%A', data_avaliacao) AS dia_semana_nome,
  EXTRACT(HOUR FROM data_avaliacao) AS hora_dia,
  COUNT(*) AS total_avaliacoes,
  ROUND(AVG(nota_real), 2) AS nota_media_periodo
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings`
WHERE data_avaliacao IS NOT NULL
GROUP BY 1, 2, 3;

CREATE OR REPLACE VIEW `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_annual_trend` AS
SELECT
  d.release_year,
  ROUND(AVG(f.nota_real), 2) AS media_nota_ano,
  COUNT(*) AS volume_avaliacoes
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings` f
JOIN `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.dim_movies` d
  ON f.movie_id = d.movie_id
WHERE d.release_year IS NOT NULL
GROUP BY 1
ORDER BY 1 DESC;

CREATE OR REPLACE VIEW `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_genre_performance` AS
SELECT
  d.release_year,
  genre,
  COUNT(*) AS total_avaliacoes,
  ROUND(AVG(f.nota_real), 2) AS nota_media_genero
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings` f
JOIN `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.dim_movies` d
  ON f.movie_id = d.movie_id
CROSS JOIN UNNEST(SPLIT(d.genres, '|')) AS genre
GROUP BY 1, 2;

CREATE OR REPLACE VIEW `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_scatter_popularity_vs_quality` AS
SELECT
  movie_id,
  title,
  genres,
  release_year,
  nota_media,
  total_avaliacoes,
  CASE
    WHEN total_avaliacoes > 2000 THEN 'Blockbuster / Lenda'
    WHEN total_avaliacoes BETWEEN 500 AND 2000 THEN 'Muito Popular'
    WHEN total_avaliacoes BETWEEN 100 AND 500 THEN 'Popular'
    ELSE 'Nicho / Cult'
  END AS categoria_popularidade
FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.vw_movie_kpis`;
