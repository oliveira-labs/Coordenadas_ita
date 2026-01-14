--- Selecionar a tabela Geo
select * from costa_geo.banco_costa.coord_geo limit 100
--------------------------------------------------------

--Converter a tabela para Delta Parquet para que funcione no Databricks

CREATE TABLE costa_geo.banco_costa.coord_geo_delta
USING DELTA AS
SELECT * FROM costa_geo.banco_costa.coord_geo

---------------------------------------------------------------------------------
----- Limpar e organizar a tabela para reconhecer lat/lon
UPDATE costa_geo.banco_costa.coord_geo
SET
  Latitudine = CAST(REPLACE(Latitudine, ',', '.') AS DOUBLE),
  Longitudine = CAST(REPLACE(Longitudine, ',', '.') AS DOUBLE)

  --------------------------------------------------------------------------------

  ---- Contagem de coordenadas únicas.

  SELECT COUNT(DISTINCT Latitudine, Longitudine) AS unique_coordinates
FROM costa_geo.banco_costa.coord_geo 
----------------------------------------------------------------------------------

-- Relação de coordenadas que possuem distancia de 1 m a  100 metros entre elas. 

WITH latest_coords AS (
  SELECT
    `ID Risorsa`,
    CAST(REPLACE(`Latitudine`, ',', '.') AS DOUBLE) AS lat,
    CAST(REPLACE(`Longitudine`, ',', '.') AS DOUBLE) AS lon,
    `Data timbratura`
  FROM (
    SELECT *,
      ROW_NUMBER() OVER (PARTITION BY `ID Risorsa` ORDER BY `Data timbratura` DESC) AS rn
    FROM costa_geo.banco_costa.coord_geo
  )
  WHERE rn = 1
),
pairs AS (
  SELECT
    a.`ID Risorsa` AS id_risorsa_a, a.lat AS lat1, a.lon AS lon1,
    b.`ID Risorsa` AS id_risorsa_b, b.lat AS lat2, b.lon AS lon2
  FROM latest_coords a
  JOIN latest_coords b
    ON (a.`ID Risorsa` < b.`ID Risorsa`)
)
SELECT
  id_risorsa_a,
  id_risorsa_b,
  CONCAT(id_risorsa_a, ' x ', id_risorsa_b) AS pontos,
  lat1, lon1, lat2, lon2,
  CONCAT(CAST(ROUND(
    6371000 * 2 * ASIN(
      SQRT(
        POWER(SIN(RADIANS((lat2 - lat1) / 2)), 2) +
        COS(RADIANS(lat1)) * COS(RADIANS(lat2)) *
        POWER(SIN(RADIANS((lon2 - lon1) / 2)), 2)
      )
    )
  ) AS INT), ' m') AS distance_meters
FROM pairs
WHERE 
  6371000 * 2 * ASIN(
    SQRT(
      POWER(SIN(RADIANS((lat2 - lat1) / 2)), 2) +
      COS(RADIANS(lat1)) * COS(RADIANS(lat2)) *
      POWER(SIN(RADIANS((lon2 - lon1) / 2)), 2)
    )
  ) BETWEEN 1 AND 100
ORDER BY distance_meters
LIMIT 1000

----------------------------------------------------------------------------------------------------------

-------- Criando a tabela resolução.

CREATE TABLE costa_geo.banco_costa.Resolucao
AS
WITH latest_coords AS (
  SELECT
    `ID Risorsa`,
    CAST(REPLACE(`Latitudine`, ',', '.') AS DOUBLE) AS lat,
    CAST(REPLACE(`Longitudine`, ',', '.') AS DOUBLE) AS lon,
    `Data timbratura`
  FROM (
    SELECT *,
      ROW_NUMBER() OVER (PARTITION BY `ID Risorsa` ORDER BY `Data timbratura` DESC) AS rn
    FROM costa_geo.banco_costa.coord_geo
  )
  WHERE rn = 1
),
pairs AS (
  SELECT
    a.`ID Risorsa` AS id_risorsa_a, a.lat AS lat1, a.lon AS lon1,
    b.`ID Risorsa` AS id_risorsa_b, b.lat AS lat2, b.lon AS lon2
  FROM latest_coords a
  JOIN latest_coords b
    ON (a.`ID Risorsa` < b.`ID Risorsa`)
)
SELECT
  id_risorsa_a,
  id_risorsa_b,
  CONCAT(id_risorsa_a, ' x ', id_risorsa_b) AS pontos,
  lat1, lon1, lat2, lon2,
  CONCAT(CAST(ROUND(
    6371000 * 2 * ASIN(
      SQRT(
        POWER(SIN(RADIANS((lat2 - lat1) / 2)), 2) +
        COS(RADIANS(lat1)) * COS(RADIANS(lat2)) *
        POWER(SIN(RADIANS((lon2 - lon1) / 2)), 2)
      )
    )
  ) AS INT), ' m') AS distance_meters
FROM pairs
WHERE 
  6371000 * 2 * ASIN(
    SQRT(
      POWER(SIN(RADIANS((lat2 - lat1) / 2)), 2) +
      COS(RADIANS(lat1)) * COS(RADIANS(lat2)) *
      POWER(SIN(RADIANS((lon2 - lon1) / 2)), 2)
    )
  ) BETWEEN 1 AND 100
ORDER BY distance_meters
LIMIT 1000

---------------------------------------------------------------------------------------