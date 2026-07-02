-- Registra el schema `cdm` (cargado por ETL/code/R-etl-synthea/run_postgres.R)
-- como fuente de datos en WebAPI, para que Atlas pueda listarla y consultarla.
--
-- Requisitos antes de ejecutar este script:
--   1. El servicio `webapi` debe haber arrancado al menos una vez, para que
--      Flyway haya creado el schema `webapi` con sus tablas.
--   2. El ETL debe haber cargado el schema `cdm` con datos y vocabularios.
--
-- Ejecutar, por ejemplo:
--   docker compose exec -T postgres psql -U omop -d omop_cdm -f - < sql/register_webapi_source.sql

INSERT INTO webapi.source (source_id, source_name, source_key, source_connection, source_dialect)
VALUES (
  1,
  'Synthea CDM',
  'SYNTHEA',
  'jdbc:postgresql://postgres:5432/omop_cdm?user=omop&password=omop',
  'postgresql'
)
ON CONFLICT (source_id) DO NOTHING;

INSERT INTO webapi.source_daimon (source_daimon_id, source_id, daimon_type, table_qualifier, priority)
VALUES
  (1, 1, 0, 'cdm', 0),     -- CDM
  (2, 1, 1, 'cdm', 1),     -- Vocabulary (ETLSyntheaBuilder carga vocabularios en el mismo schema `cdm`)
  (3, 1, 5, 'cdm', 0),     -- Temp (se reutiliza `cdm`; crear un schema `cdm_temp` dedicado si Atlas lo requiere)
  (4, 1, 2, 'results', 1)  -- Results (poblado por el servicio `achilles`; ver create_results_schema.sql)
ON CONFLICT (source_daimon_id) DO NOTHING;
