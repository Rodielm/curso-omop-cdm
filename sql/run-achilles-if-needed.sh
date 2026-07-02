#!/usr/bin/env bash
set -euo pipefail

echo "[achilles] Comprobando si ${ACHILLES_RES_SCHEMA}.achilles_results ya tiene datos..."

HAS_DATA=$(Rscript -e '
  library(httr)
  library(DatabaseConnector)
  db_conf <- parse_url(Sys.getenv("ACHILLES_DB_URI"))
  conn <- connect(createConnectionDetails(
    dbms = db_conf$scheme,
    user = Sys.getenv("ACHILLES_DB_USERNAME"),
    password = Sys.getenv("ACHILLES_DB_PASSWORD"),
    server = paste(db_conf$hostname, db_conf$path, sep = "/"),
    port = db_conf$port
  ))
  on.exit(disconnect(conn))
  exists <- tryCatch({
    res <- querySql(conn, paste0(
      "select count(*) as n from ", Sys.getenv("ACHILLES_RES_SCHEMA"), ".achilles_results"
    ))
    res$N[1] > 0
  }, error = function(e) FALSE)
  cat(if (exists) "yes" else "no")
' 2>/dev/null | tail -1)

if [ "$HAS_DATA" = "yes" ]; then
  echo "[achilles] Ya hay resultados, se omite la ejecución de Achilles."
  exit 0
fi

echo "[achilles] Ejecutando Achilles contra el schema ${ACHILLES_CDM_SCHEMA}..."

# No se usa /opt/achilles/entrypoint.r directamente porque, tras escribir
# correctamente los resultados en la base de datos, ese script intenta un
# paso adicional de exportación a JSON (exportToJson) que falla con CDMs
# pequeños ("argument txt is missing" en jsonlite::fromJSON) y aborta con
# código de error aunque los datos ya se guardaron. Atlas/WebAPI leen los
# resultados directo de la base de datos, no de esos archivos JSON, así que
# se llama a achilles::achilles() directamente y se omite exportToJson.
Rscript -e '
  library(httr)
  library(Achilles)
  db_conf <- parse_url(Sys.getenv("ACHILLES_DB_URI"))
  connectionDetails <- DatabaseConnector::createConnectionDetails(
    dbms = db_conf$scheme,
    user = Sys.getenv("ACHILLES_DB_USERNAME"),
    password = Sys.getenv("ACHILLES_DB_PASSWORD"),
    server = paste(db_conf$hostname, db_conf$path, sep = "/"),
    port = db_conf$port
  )
  achilles(
    connectionDetails,
    cdmDatabaseSchema = Sys.getenv("ACHILLES_CDM_SCHEMA"),
    resultsDatabaseSchema = Sys.getenv("ACHILLES_RES_SCHEMA"),
    vocabDatabaseSchema = Sys.getenv("ACHILLES_VOCAB_SCHEMA"),
    sourceName = Sys.getenv("ACHILLES_SOURCE", "unknown"),
    cdmVersion = Sys.getenv("ACHILLES_CDM_VERSION", "5.4"),
    createIndices = TRUE,
    numThreads = as.numeric(Sys.getenv("ACHILLES_NUM_THREADS", "1"))
  )
'

echo "[achilles] Listo."
