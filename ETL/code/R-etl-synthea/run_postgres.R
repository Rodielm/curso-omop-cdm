#!/usr/bin/env Rscript

# Driver to build a PostgreSQL copy of Synthea v3.3 in OMOP CDM v5.4.
# Same pipeline as run.R (DuckDB), targeting the Postgres service from
# the repo's docker-compose.yml instead of a local DuckDB file.
#
# Unlike DuckDB, PostgreSQL supports schemas natively, so the
# materializeSchemaQualifiedTables() workaround from schemaFix.R is not needed here.

library(ETLSyntheaBuilder)
library(DatabaseConnector)
library(SqlRender)

# Local folders carrying raw Synthea exports and OMOP vocabularies.
syntheaDir <- file.path("data", "syntheaRaw")
vocabDir <- file.path("data", "vocabulary")
if (!dir.exists(syntheaDir)) {
  stop(sprintf("Synthea source directory not found: %s", syntheaDir))
}
if (!dir.exists(vocabDir)) {
  stop(sprintf("Vocabulary directory not found: %s", vocabDir))
}

# Connection details for the Postgres container (see docker-compose.yml / .env).
connectionDetails <- DatabaseConnector::createConnectionDetails(
  dbms = "postgresql",
  server = sprintf(
    "%s/%s",
    Sys.getenv("POSTGRES_HOST", "localhost"),
    Sys.getenv("POSTGRES_DB", "omop_cdm")
  ),
  port = as.integer(Sys.getenv("POSTGRES_PORT", "5432")),
  user = Sys.getenv("POSTGRES_USER", "omop"),
  password = Sys.getenv("POSTGRES_PASSWORD", "omop")
)

# Schemas and versions.
cdmVersion <- "5.4"
syntheaVersion <- "3.3.0"
cdmSchema <- "cdm"
syntheaSchema <- "synthea_native"

# Create the target schemas if they don't already exist.
conn <- DatabaseConnector::connect(connectionDetails)
for (schemaName in c(cdmSchema, syntheaSchema)) {
  schemaSql <- SqlRender::render("create schema if not exists @schema;", schema = schemaName)
  schemaSql <- SqlRender::translate(schemaSql, targetDialect = connectionDetails$dbms)
  DatabaseConnector::executeSql(conn, schemaSql)
}
DatabaseConnector::disconnect(conn)

# Create empty OMOP CDM tables.
ETLSyntheaBuilder::CreateCDMTables(connectionDetails, cdmSchema, cdmVersion)

# Create native Synthea staging tables.
ETLSyntheaBuilder::CreateSyntheaTables(connectionDetails, syntheaSchema, syntheaVersion)

# Load Synthea CSV exports into staging.
ETLSyntheaBuilder::LoadSyntheaTables(connectionDetails, syntheaSchema, syntheaDir)

# Import OMOP vocabulary files.
ETLSyntheaBuilder::LoadVocabFromCsv(connectionDetails, cdmSchema, vocabDir, delimiter = ",")

# Build vocabulary mappings and visit rollups.
ETLSyntheaBuilder::CreateMapAndRollupTables(connectionDetails, cdmSchema, syntheaSchema, cdmVersion, syntheaVersion)

# Add optional performance indexes.
ETLSyntheaBuilder::CreateExtraIndices(connectionDetails, cdmSchema, syntheaSchema, syntheaVersion)

# Populate OMOP clinical event tables.
ETLSyntheaBuilder::LoadEventTables(connectionDetails, cdmSchema, syntheaSchema, cdmVersion, syntheaVersion)

message("PostgreSQL ETL completed. Data loaded into schemas '", cdmSchema, "' and '", syntheaSchema, "'.")
