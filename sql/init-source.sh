#!/usr/bin/env bash
set -euo pipefail

export PGPASSWORD="${POSTGRES_PASSWORD:-omop}"
PSQL="psql -h postgres -U ${POSTGRES_USER:-omop} -d ${POSTGRES_DB:-omop_cdm} -v ON_ERROR_STOP=1"

echo "[init-source] Registrando el schema cdm como fuente de datos en WebAPI..."
$PSQL -f /sql/register_webapi_source.sql
echo "[init-source] Listo."
