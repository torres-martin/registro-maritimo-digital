#!/usr/bin/env bash
# Sprint 9 · Prueba de restauración de las copias de respaldo.
#
# Simula una pérdida total de datos en el despliegue de pruebas y comprueba que el respaldo
# la recupera:
#   1. Crea una solicitud real por la API (armador, con su PDF).
#   2. Anota cuántas filas tiene cada tabla y el SHA-256 del PDF que guardó el sistema.
#   3. Respalda con scripts/respaldo.sh.
#   4. Desastre: borra la base y vacía uploads. Comprueba que la solicitud ya no existe.
#   5. Restaura con scripts/restaurar.sh.
#   6. Comprueba que las filas de cada tabla coinciden, que la solicitud vuelve a verse por la
#      API y que su PDF es idéntico byte a byte.
# Deja el resultado en <respaldo>/prueba-restauracion.txt.
#
# Uso:   ./scripts/prueba-restauracion.sh
# Requisitos: el despliegue de pruebas levantado (docker compose up -d --build).
# ATENCIÓN: borra y restaura los datos del despliegue de pruebas. No usar en producción.
set -euo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")/.."

PUERTO="${PRUEBAS_PUERTO:-8080}"
URL="http://localhost:$PUERTO"
PDF="scripts/datos/documento-prueba.pdf"
DESTINO="respaldos/prueba-restauracion-$(date +%Y%m%d-%H%M%S)"
mkdir -p respaldos
TMP="$(mktemp -d respaldos/.tmp.XXXXXX)"   # ruta relativa: funciona igual en Linux y en Git Bash
trap 'rm -rf "$TMP"' EXIT
TABLAS="usuarios naves borradores_solicitud bitacora_auditoria flyway_schema_history"

sql() {
  docker compose exec -T db sh -c "exec mysql -uroot -p\"\$MARIADB_ROOT_PASSWORD\" -N -B amp_registro_db -e \"$1\""
}

conteos() {
  for t in $TABLAS; do printf '%s=%s\n' "$t" "$(sql "SELECT COUNT(*) FROM $t")"; done
}

# Inicia sesión y deja las cookies (JSESSIONID y XSRF-TOKEN) en $TMP/$1.cookies
sesion() {
  local jar="$TMP/$1.cookies"
  curl -sf -c "$jar" -b "$jar" "$URL/api/csrf" > /dev/null
  curl -sf -c "$jar" -b "$jar" -H "X-XSRF-TOKEN: $(token "$1")" -H "Content-Type: application/json" \
    -d "{\"correo\":\"$2\",\"password\":\"1234567\"}" "$URL/api/auth/login" > /dev/null
  curl -sf -c "$jar" -b "$jar" "$URL/api/csrf" > /dev/null
}

token() { awk '$6 == "XSRF-TOKEN" { print $7 }' "$TMP/$1.cookies" | tail -n 1; }

# IMO con dígito de control válido (DEF-01)
imo_valido() {
  local d=(9 $((RANDOM % 10)) $((RANDOM % 10)) $((RANDOM % 10)) $((RANDOM % 10)) $((RANDOM % 10)))
  local suma=0 i
  for i in 0 1 2 3 4 5; do suma=$((suma + d[i] * (7 - i))); done
  printf '%s%s%s%s%s%s%s' "${d[@]}" $((suma % 10))
}

esperar_app() {
  for i in $(seq 1 60); do curl -sf "$URL/login.html" > /dev/null && return 0; sleep 3; done
  echo "La aplicación no responde en $URL" >&2; return 1
}

echo "== 1. Creando una solicitud de prueba por la API"
esperar_app
sesion armador naviera@amp.com
respuesta=$(curl -sf -b "$TMP/armador.cookies" -c "$TMP/armador.cookies" -H "X-XSRF-TOKEN: $(token armador)" \
  -F "documentoBase=Venta judicial" -F "fechaCelebracion=2025-01-15" \
  -F "nombreTransmitente=Transmitente de Prueba S.A." -F "propietario=Naviera de Prueba S.A." \
  -F "nombreNave=Nave Respaldo S9" -F "imo=$(imo_valido)" -F "tipoNave=Granelero" \
  -F "solicitante=Solicitante de Prueba" -F "abogado=Abogado de Prueba" \
  -F "documento=@$PDF;type=application/pdf" "$URL/api/naves")
TRAMITE=$(echo "$respuesta" | sed -E 's/.*"tramite":"([^"]+)".*/\1/')
ID=$((10#${TRAMITE##*-}))
echo "   Solicitud $TRAMITE (id $ID)"

echo "== 2. Estado antes del respaldo"
sesion funcionario funcionario@amp.com
curl -sf -b "$TMP/funcionario.cookies" "$URL/api/naves/$ID/documento" -o "$TMP/antes.pdf"
SHA_ANTES=$(sha256sum "$TMP/antes.pdf" | cut -d' ' -f1)
conteos > "$TMP/conteos-antes.txt"
cat "$TMP/conteos-antes.txt" | sed 's/^/   /'
echo "   PDF de $TRAMITE: $SHA_ANTES"

echo "== 3. Respaldo"
./scripts/respaldo.sh "$DESTINO"

echo "== 4. Desastre simulado: se borra la base y se vacía uploads"
sql "DROP TABLE IF EXISTS bitacora_auditoria, borradores_solicitud, naves, usuarios, flyway_schema_history"
docker compose exec -T app sh -c 'rm -rf /app/uploads/*'
quedan=$(sql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'amp_registro_db'")
pdfs=$(docker compose exec -T app sh -c 'ls /app/uploads | wc -l')
echo "   Tablas que quedan: $quedan · PDF que quedan: $pdfs"
[ "$quedan" = "0" ] && [ "$pdfs" = "0" ] || { echo "El desastre simulado no borró todo" >&2; exit 1; }

echo "== 5. Restauración"
./scripts/restaurar.sh "$DESTINO"

echo "== 6. Comprobaciones después de restaurar"
conteos > "$TMP/conteos-despues.txt"
fallos=0
if diff "$TMP/conteos-antes.txt" "$TMP/conteos-despues.txt" > /dev/null; then
  echo "   OK  Filas por tabla iguales al estado antes del respaldo"
else
  echo "   FALLA  Las filas por tabla no coinciden:"; diff "$TMP/conteos-antes.txt" "$TMP/conteos-despues.txt" || true; fallos=1
fi

sesion funcionario2 funcionario@amp.com
detalle=$(curl -sf -b "$TMP/funcionario2.cookies" "$URL/api/naves/$ID" || true)
if echo "$detalle" | grep -q "\"tramite\":\"$TRAMITE\""; then
  echo "   OK  La solicitud $TRAMITE se ve otra vez por la API"
else
  echo "   FALLA  La solicitud $TRAMITE no aparece por la API"; fallos=1
fi

curl -sf -b "$TMP/funcionario2.cookies" "$URL/api/naves/$ID/documento" -o "$TMP/despues.pdf" || true
SHA_DESPUES=$( [ -f "$TMP/despues.pdf" ] && sha256sum "$TMP/despues.pdf" | cut -d' ' -f1 || echo "sin archivo")
if [ "$SHA_ANTES" = "$SHA_DESPUES" ]; then
  echo "   OK  El PDF restaurado es idéntico (SHA-256 $SHA_DESPUES)"
else
  echo "   FALLA  El PDF restaurado no coincide ($SHA_DESPUES)"; fallos=1
fi

{
  echo "Prueba de restauración · $(date '+%Y-%m-%d %H:%M:%S')"
  echo "Respaldo: $DESTINO"
  echo "Solicitud de control: $TRAMITE (id $ID)"
  echo "Filas antes:"; sed 's/^/  /' "$TMP/conteos-antes.txt"
  echo "Filas después:"; sed 's/^/  /' "$TMP/conteos-despues.txt"
  echo "PDF antes:   $SHA_ANTES"
  echo "PDF después: $SHA_DESPUES"
  [ "$fallos" = "0" ] && echo "RESULTADO: OK" || echo "RESULTADO: FALLA"
} > "$DESTINO/prueba-restauracion.txt"

if [ "$fallos" = "0" ]; then
  echo "PRUEBA DE RESTAURACIÓN: OK  (detalle en $DESTINO/prueba-restauracion.txt)"
else
  echo "PRUEBA DE RESTAURACIÓN: FALLA  (detalle en $DESTINO/prueba-restauracion.txt)" >&2
  exit 1
fi
