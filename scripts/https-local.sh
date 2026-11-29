#!/usr/bin/env bash
# Sprint 9: arranca la aplicación con el perfil "prod" y HTTPS en la máquina local.
#
# 1. Si no existe certs/localhost.p12, lo crea con mkcert (certificado de confianza local,
#    el navegador muestra el candado sin advertencias). En macOS: brew install mkcert
# 2. Lee las variables de .env (copiar .env.example como .env la primera vez).
# 3. Arranca con SPRING_PROFILES_ACTIVE=prod: HTTPS en 8443 y HTTP 8080 -> 301 a HTTPS.
#
# Uso:   ./scripts/https-local.sh
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "Falta el archivo .env. Créalo con:  cp .env.example .env  (y revisa sus valores)" >&2
  exit 1
fi

if [ ! -f certs/localhost.p12 ]; then
  if ! command -v mkcert >/dev/null 2>&1; then
    echo "Falta mkcert. En macOS:  brew install mkcert" >&2
    exit 1
  fi
  mkdir -p certs
  mkcert -install
  mkcert -pkcs12 -p12-file certs/localhost.p12 localhost 127.0.0.1 ::1
  echo "Certificado creado en certs/localhost.p12 (clave: changeit)"
fi

set -a
# shellcheck disable=SC1091
. ./.env
set +a

exec sh mvnw spring-boot:run
