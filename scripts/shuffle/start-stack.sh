#!/usr/bin/env bash
# Starts the Shuffle stack in the only order that yields a working orborus:
# OpenSearch, backend, frontend, Tenzir, then orborus. The backend must be
# answering before the orborus starts, otherwise the leader UUID in the
# backend does not match the new orborus.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT/configs/shuffle"
set -a
. ./.env
set +a

API="http://localhost:${BACKEND_PORT:-5001}"
OS="https://localhost:9201"
WAZUH_NETWORK="${WAZUH_NETWORK:-wazuh_default}"

log() { printf '%s\n' "$*"; }

docker network inspect "$WAZUH_NETWORK" >/dev/null 2>&1 ||
  { log "rede $WAZUH_NETWORK ausente: suba o Wazuh antes do Shuffle"; exit 1; }

log "subindo OpenSearch do Shuffle"
docker compose up -d opensearch >/dev/null
for _ in $(seq 1 60); do
  status="$(curl -sk -u "admin:${SHUFFLE_OPENSEARCH_PASSWORD}" "$OS/_cluster/health" 2>/dev/null | jq -r .status 2>/dev/null || true)"
  [ "$status" = "green" ] || [ "$status" = "yellow" ] && break
  sleep 5
done
[ "${status:-}" = "green" ] || [ "${status:-}" = "yellow" ] ||
  { log "OpenSearch do Shuffle não ficou pronto"; exit 1; }
log "OpenSearch: $status"

log "subindo backend e esperando o login"
docker compose up -d backend >/dev/null
login=false
for _ in $(seq 1 60); do
  login="$(curl -sS -m 5 -X POST "$API/api/v1/login" -H 'Content-Type: application/json' \
    -d "{\"username\":\"${SHUFFLE_DEFAULT_USERNAME}\",\"password\":\"${SHUFFLE_DEFAULT_PASSWORD}\"}" 2>/dev/null |
    jq -r .success 2>/dev/null || true)"
  [ "$login" = "true" ] && break
  sleep 5
done
[ "$login" = "true" ] || { log "backend do Shuffle não aceitou login"; exit 1; }
log "backend: login ok"

log "subindo frontend, Tenzir e orborus"
docker compose up -d frontend >/dev/null
# O orborus pode criar um tenzir-node sem as labels do compose; o nome fixo
# conflita e o serviço declarado não sobe. Remover o órfão antes de subir.
docker rm -f tenzir-node >/dev/null 2>&1 || true
docker compose up -d tenzir >/dev/null
docker compose up -d orborus >/dev/null
sleep 15

if docker logs shuffle-orborus 2>&1 | tail -30 | grep -q "Another Orborus"; then
  log "orborus não assumiu a fila; reiniciando backend e orborus na ordem"
  docker compose stop orborus backend >/dev/null
  docker compose up -d backend >/dev/null
  for _ in $(seq 1 60); do
    login="$(curl -sS -m 5 -X POST "$API/api/v1/login" -H 'Content-Type: application/json' \
      -d "{\"username\":\"${SHUFFLE_DEFAULT_USERNAME}\",\"password\":\"${SHUFFLE_DEFAULT_PASSWORD}\"}" 2>/dev/null |
      jq -r .success 2>/dev/null || true)"
    [ "$login" = "true" ] && break
    sleep 5
  done
  docker compose up -d orborus >/dev/null
  sleep 10
fi

if docker logs shuffle-orborus 2>&1 | tail -30 | grep -q "Another Orborus"; then
  log "orborus ainda sem liderança; verificar a fila no Shuffle"
  exit 1
fi
log "Shuffle pronto"
