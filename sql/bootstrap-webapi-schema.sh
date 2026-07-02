#!/usr/bin/env bash
set -uo pipefail

# Arranca WebAPI en segundo plano solo para que Flyway migre el schema
# `webapi`, y sale apenas confirma que quedó listo -- no necesitamos que
# Tomcat siga sirviendo tráfico en este contenedor "de un solo uso".
/__cacert_entrypoint.sh /bin/sh -c "exec java \${DEFAULT_JAVA_OPTS} \${JAVA_OPTS} -cp \".:WebAPI.jar:WEB-INF/lib/*.jar\${CLASSPATH}\" org.springframework.boot.loader.WarLauncher" &
JAVA_PID=$!

echo "[webapi-bootstrap] Esperando a que Flyway migre el schema webapi..."
for i in $(seq 1 60); do
  if curl -sf http://localhost:8080/WebAPI/info >/dev/null 2>&1; then
    echo "[webapi-bootstrap] Schema webapi listo. Deteniendo este arranque temporal."
    kill "$JAVA_PID" 2>/dev/null
    wait "$JAVA_PID" 2>/dev/null
    exit 0
  fi
  sleep 2
done

echo "[webapi-bootstrap] Tiempo de espera agotado esperando a WebAPI." >&2
kill "$JAVA_PID" 2>/dev/null
exit 1
