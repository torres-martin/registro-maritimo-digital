#!/usr/bin/env bash
# Sprint 9 · Restaura un respaldo hecho con scripts/respaldo.sh en el despliegue de pruebas.
#
# REEMPLAZA la base amp_registro_db y la carpeta uploads por las del respaldo.
#   1. Comprueba SHA256SUMS (si el respaldo está dañado, no toca nada).
#   2. Detiene la aplicación para que nadie escriba durante la restauración.
#   3. Recrea la base y carga el volcado; reemplaza uploads.
#   4. Arranca la aplicación y espera a que responda.
#
# Uso:   ./scripts/restaurar.sh respaldos/AAAAMMDD-HHMMSS
set -euo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")/.."

ORIGEN="${1:?Indica la carpeta del respaldo, por ejemplo respaldos/20261201-090000}"
PUERTO="${PRUEBAS_PUERTO:-8080}"

echo "== Comprobando el respaldo"
(cd "$ORIGEN" && sha256sum -c SHA256SUMS)

echo "== Deteniendo la aplicación"
docker compose stop app

echo "== Restaurando la base amp_registro_db"
docker compose exec -T db sh -c \
  'exec mysql -uroot -p"$MARIADB_ROOT_PASSWORD" -e "DROP DATABASE IF EXISTS amp_registro_db; CREATE DATABASE amp_registro_db;"'
gzip -dc "$ORIGEN/amp_registro_db.sql.gz" | docker compose exec -T db sh -c \
  'exec mysql -uroot -p"$MARIADB_ROOT_PASSWORD" amp_registro_db'

echo "== Restaurando la carpeta uploads"
# La aplicación está detenida: se usa un contenedor temporal con el mismo volumen.
docker compose run --rm --no-deps -T --entrypoint sh app \
  -c 'rm -rf /app/uploads/* && tar -C /app -xzf -' < "$ORIGEN/uploads.tar.gz"

echo "== Arrancando la aplicación"
docker compose start app
for i in $(seq 1 60); do
  if curl -sf "http://localhost:$PUERTO/login.html" > /dev/null; then
    echo "Restauración completa: la aplicación responde en http://localhost:$PUERTO"
    exit 0
  fi
  sleep 3
done
echo "La aplicación no arrancó después de restaurar" >&2
docker compose logs --tail 50 app >&2
exit 1
