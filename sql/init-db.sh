#!/usr/bin/env bash
set -euo pipefail

export PGPASSWORD="${POSTGRES_PASSWORD:-omop}"
PSQL="psql -h postgres -U ${POSTGRES_USER:-omop} -d ${POSTGRES_DB:-omop_cdm} -v ON_ERROR_STOP=1"

echo "[init-db] Comprobando si el schema cdm ya tiene datos..."
if $PSQL -tAc "select to_regclass('cdm.person') is not null" | grep -q t \
  && [ "$($PSQL -tAc 'select count(*) from cdm.person')" -gt 0 ]; then
  echo "[init-db] cdm.person ya tiene datos, se omite la carga."
else
  echo "[init-db] Creando schema cdm y tablas OMOP-CDM v5.4..."
  $PSQL -f /sql/create_cdm_schema.sql
  echo "[init-db] Cargando datos desde /etl-data..."
  $PSQL -f /sql/load_cdm_data.sql
fi

echo "[init-db] Creando schema results (si no existe)..."
$PSQL -f /sql/create_results_schema.sql

echo "[init-db] Listo."
