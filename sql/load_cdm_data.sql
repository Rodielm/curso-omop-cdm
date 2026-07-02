-- Carga los CSV ya generados (ETL/data/vocabulary y ETL/data/syntheaCDM) en el
-- schema `cdm` creado por create_cdm_schema.sql.
--
-- docker-compose.yml monta ./ETL/data como /etl-data (solo lectura) y ./sql
-- como /sql dentro del contenedor `postgres`. Ejecutar con psql DENTRO del
-- contenedor (no en el host) para que las rutas /etl-data/... se resuelvan:
--   docker compose exec postgres psql -U omop -d omop_cdm -f /sql/load_cdm_data.sql

-- Vocabularios (deben cargarse antes que las tablas clínicas por las FKs a concept_id)
\copy cdm.concept FROM '/etl-data/vocabulary/concept.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.vocabulary FROM '/etl-data/vocabulary/vocabulary.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.domain FROM '/etl-data/vocabulary/domain.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.concept_class FROM '/etl-data/vocabulary/concept_class.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.concept_relationship FROM '/etl-data/vocabulary/concept_relationship.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.relationship FROM '/etl-data/vocabulary/relationship.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.concept_synonym FROM '/etl-data/vocabulary/concept_synonym.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.concept_ancestor FROM '/etl-data/vocabulary/concept_ancestor.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')

-- Datos clínicos (Synthea ya transformado a CDM v5.4)
\copy cdm.cdm_source FROM '/etl-data/syntheaCDM/cdm_source.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.location FROM '/etl-data/syntheaCDM/location.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.care_site FROM '/etl-data/syntheaCDM/care_site.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.provider FROM '/etl-data/syntheaCDM/provider.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.person FROM '/etl-data/syntheaCDM/person.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.observation_period FROM '/etl-data/syntheaCDM/observation_period.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.visit_occurrence FROM '/etl-data/syntheaCDM/visit_occurrence.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.visit_detail FROM '/etl-data/syntheaCDM/visit_detail.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.condition_occurrence FROM '/etl-data/syntheaCDM/condition_occurrence.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.drug_exposure FROM '/etl-data/syntheaCDM/drug_exposure.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.procedure_occurrence FROM '/etl-data/syntheaCDM/procedure_occurrence.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.device_exposure FROM '/etl-data/syntheaCDM/device_exposure.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.measurement FROM '/etl-data/syntheaCDM/measurement.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.observation FROM '/etl-data/syntheaCDM/observation.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.death FROM '/etl-data/syntheaCDM/death.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.note FROM '/etl-data/syntheaCDM/note.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.note_nlp FROM '/etl-data/syntheaCDM/note_nlp.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.specimen FROM '/etl-data/syntheaCDM/specimen.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.fact_relationship FROM '/etl-data/syntheaCDM/fact_relationship.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.payer_plan_period FROM '/etl-data/syntheaCDM/payer_plan_period.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.cost FROM '/etl-data/syntheaCDM/cost.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.drug_era FROM '/etl-data/syntheaCDM/drug_era.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.dose_era FROM '/etl-data/syntheaCDM/dose_era.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.condition_era FROM '/etl-data/syntheaCDM/condition_era.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.episode FROM '/etl-data/syntheaCDM/episode.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.episode_event FROM '/etl-data/syntheaCDM/episode_event.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.drug_strength FROM '/etl-data/syntheaCDM/drug_strength.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.source_to_concept_map FROM '/etl-data/syntheaCDM/source_to_concept_map.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.cohort FROM '/etl-data/syntheaCDM/cohort.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
\copy cdm.cohort_definition FROM '/etl-data/syntheaCDM/cohort_definition.csv' WITH (FORMAT csv, HEADER true, QUOTE '"')
