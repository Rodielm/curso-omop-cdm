## Instalación

### Requisitos software

- Instalar [Java](https://www.java.com/en/download/help/download_options.html)
- Instalar [R](https://cran.r-project.org/) and [R-Studio](https://posit.co/download/rstudio-desktop/) (Opcional)
- Instalar [DBT](https://docs.getdbt.com/docs/core/installation-overview) (Opcional, requires Python installation) 
  
### Instalación de herramientas OHDSI

- Descargar [WhiteRabbit + Rabbit-in-a-Hat](https://github.com/OHDSI/WhiteRabbit/releases/download/v1.0.0/WhiteRabbit_v1.0.0.zip)
- Descargar [Usagi](https://github.com/OHDSI/Usagi/releases/download/v1.4.3/Usagi_v1.4.3.jar)

### Datos
- Instalar [SQLite Browser](https://sqlitebrowser.org/)
- Descargar [datos de ejemplo (Synthea)](https://synthetichealth.github.io/synthea-sample-data/downloads/latest/synthea_sample_data_csv_latest.zip)
- Descargar [datos en formato OMOP-CDM (Eunomia)](https://github.com/OHDSI/EunomiaDatasets)

### Entorno completo con Docker (opcional)

El repositorio incluye un `docker-compose.yml` que levanta todo el entorno del curso — base de datos, panel SQL, y el stack de Atlas para crear cohortes — con un solo comando, sin pasos manuales:

```bash
./setup.sh
```

(equivalente a `cp .env.example .env && docker compose up -d`).

La primera vez tarda unos minutos: por detrás, el propio `docker compose up` encadena automáticamente, en orden, todo lo necesario:

1. **postgres**: motor PostgreSQL 15.
2. **init-db**: crea el schema `cdm` (modelo OMOP-CDM v5.4) y carga los datos ya transformados de Synthea (`ETL/data/syntheaCDM/`) y los vocabularios (`ETL/data/vocabulary/`). Si el schema ya tiene datos de una ejecución anterior, no vuelve a cargarlos.
3. **webapi-bootstrap**: arranque temporal de WebAPI usado solo para que cree su propio schema (`webapi`); se apaga solo en cuanto termina.
4. **init-source**: registra el schema `cdm` como fuente de datos en WebAPI (concept ids del CDM, vocabularios, y resultados de Achilles).
5. **achilles**: corre la herramienta de caracterización de datos de OHDSI contra `cdm`, para que las pestañas Data Density/Person Report de Atlas tengan contenido. Si ya se corrió antes, no se repite.
6. **webapi**: el backend real, ya arranca con la fuente y los reportes disponibles desde el primer momento (no hace falta reiniciarlo).
7. **atlas** y **pgadmin**: interfaces web.

Cuando termina, deberías ver todos los contenedores `Up`/`healthy` en `docker compose ps` (los de un solo uso — `init-db`, `webapi-bootstrap`, `init-source`, `achilles` — quedan en `Exited (0)`, eso es normal):

- Atlas: http://localhost:8081/atlas/ (o el puerto que configures en `ATLAS_PORT`)
- pgAdmin: http://localhost:5050 (credenciales en `.env`)
- Postgres: `localhost:5432` (credenciales en `.env`)

Requiere [Docker](https://docs.docker.com/get-docker/) y [Docker Compose](https://docs.docker.com/compose/install/) instalados.

**Nota sobre datos propios:** si en vez de los CSV ya incluidos en `ETL/data/` quieres transformar tu propio conjunto de datos Synthea desde cero, sigue [ETL/code/R-etl-synthea/README.md](ETL/code/R-etl-synthea/README.md) (requiere R) antes de correr `./setup.sh` — `init-db` detecta si `cdm.person` ya tiene filas y no sobrescribe nada.

**Nota sobre `SECURITY_ORIGIN`:** si cambias `WEBAPI_PORT` o `ATLAS_PORT` en `.env`, `docker-compose.yml` ya mantiene `SECURITY_ORIGIN` del servicio `webapi` sincronizado con `ATLAS_PORT` automáticamente — no hace falta editarlo a mano.

#### Volver a correr Achilles manualmente

Si cargas datos nuevos en `cdm` más adelante y quieres refrescar los reportes de Atlas:

```bash
docker compose exec postgres psql -U omop -d omop_cdm -c "truncate results.achilles_results;"
docker compose up achilles
```

(el `truncate` es necesario porque el servicio `achilles` se salta la ejecución si ya detecta resultados existentes).

