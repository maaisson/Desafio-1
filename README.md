# 🎬 MovieLens Analytics Pipeline (GCP + BigQuery)

## 📖 Descrição
Projeto de pipeline de dados utilizando MovieLens com GCS, BigQuery e Metabase.

## 🏗️ Arquitetura
GCS (CSV) → BigQuery (External Tables → Silver → Gold) → Metabase

## ⚙️ Execução
1. Upload CSV no GCS
2. Criar external tables no BigQuery
3. Transformações SQL (Silver/Gold)
4. Conectar Metabase
5. Criar dashboards

## 🧠 Queries
### 📊 HeatMap ###
```sql
    SELECT
        EXTRACT(DAYOFWEEK FROM data_avaliacao) AS dia_semana_num,
        FORMAT_TIMESTAMP('%A', data_avaliacao) AS dia_semana_nome,
        EXTRACT(HOUR FROM data_avaliacao) AS hora_dia,
        COUNT(*) AS total_avaliacoes
    FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings`
    WHERE data_avaliacao IS NOT NULL
    GROUP BY 1,2,3;
```
### 📊 (Popularidade vs Qualidade) ###
```sql 
    SELECT
        movie_id,
        AVG(nota_real) AS nota_media,
        COUNT(user_id) AS total_avaliacoes,
        CASE 
            WHEN COUNT(user_id) > 2000 THEN 'Blockbuster / Lenda'
            WHEN COUNT(user_id) BETWEEN 500 AND 2000 THEN 'Muito Popular'
            WHEN COUNT(user_id) BETWEEN 100 AND 500 THEN 'Popular'
            ELSE 'Nicho / Cult'
        END AS categoria_popularidade
    FROM `project-dc30dd84-3abc-41bc-9f3.movielens_analytics.fact_ratings`
    GROUP BY movie_id
    HAVING COUNT(user_id) > 50;
```

## 📊 Dashboard
![alt text](dashboard-1.png)

## 🚀 Tecnologias
- GCS
- BigQuery
- Metabase
- Docker
- SQL
