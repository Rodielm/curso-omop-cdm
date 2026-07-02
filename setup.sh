#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if [ ! -f .env ]; then
  echo "Creando .env a partir de .env.example..."
  cp .env.example .env
fi

set -a
source .env
set +a

echo "Levantando el stack OMOP-CDM (Postgres, pgAdmin, WebAPI, Atlas)..."
echo "La primera vez tarda unos minutos: carga el modelo OMOP-CDM, registra la"
echo "fuente en WebAPI y corre Achilles antes de dejar todo listo."
echo

docker compose up -d

echo
echo "Progreso de los pasos de inicialización (Ctrl+C para dejar de ver logs; los servicios siguen en pie):"
docker compose logs -f init-db webapi-bootstrap init-source achilles 2>&1 || true

echo
echo "Listo. Servicios disponibles:"
echo "  - Atlas:   http://localhost:${ATLAS_PORT:-8081}/atlas/"
echo "  - pgAdmin: http://localhost:${PGADMIN_PORT:-5050}"
