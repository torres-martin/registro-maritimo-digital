#!/usr/bin/env bash
# Sprint 9 · Copia de respaldo del despliegue de pruebas (docker-compose.yml).
#
# Respalda:
#   1. La base amp_registro_db con mysqldump (consistente: --single-transaction).
#   2. La carpeta uploads con los PDF de las solicitudes.
# y escribe SHA256SUMS para comprobar que el respaldo no se dañó.
#
# Uso:   ./scripts/respaldo.sh [carpeta-destino]
#        Por defecto: respaldos/AAAAMMDD-HHMMSS
# Requisitos: el despliegue de pruebas levantado (docker compose up -d).
set -euo pipefail
export MSYS_NO_PATHCONV=1          # Git Bash en Windows: no convertir rutas como /app
cd "$(dirname "$0")/.."

DESTINO="${1:-respaldos/$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$DESTINO"

echo "== Respaldando la base amp_registro_db"
docker compose exec -T db sh -c \
  'exec mysqldump -uroot -p"$MARIADB_ROOT_PASSWORD" --single-transaction --routines --triggers --hex-blob amp_registro_db' \
  | gzip > "$DESTINO/amp_registro_db.sql.gz"

echo "== Respaldando la carpeta uploads"
docker compose exec -T app tar -C /app -czf - uploads > "$DESTINO/uploads.tar.gz"

# Comprobaciones mínimas: el volcado terminó bien y el tar se puede leer.
gzip -dc "$DESTINO/amp_registro_db.sql.gz" | tail -n 1 | grep -q "Dump completed" \
  || { echo "El volcado de la base está incompleto" >&2; exit 1; }
tar -tzf "$DESTINO/uploads.tar.gz" > /dev/null

(cd "$DESTINO" && sha256sum amp_registro_db.sql.gz uploads.tar.gz > SHA256SUMS)

archivos=$(tar -tzf "$DESTINO/uploads.tar.gz" | grep -c '\.pdf$' || true)
echo "Respaldo listo en $DESTINO"
echo "  base:    $(du -h "$DESTINO/amp_registro_db.sql.gz" | cut -f1)"
echo "  uploads: $archivos PDF ($(du -h "$DESTINO/uploads.tar.gz" | cut -f1))"
