#!/usr/bin/env bash
# Imports the SOAR workflow and leaves it usable in a local Shuffle instance.
#
# The Shuffle backend ties a workflow to the owner and the organization. A JSON
# exported from another database carries the old owner, org and trigger; the API
# then hides the workflow and the executions endpoint returns 401. This script
# aligns the workflow with the current admin user and org, fixes the webhook
# branch when the trigger id changes, updates the Wazuh hook URL, restarts the
# backend so the org cache is reloaded, and verifies one synthetic execution.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SHUFFLE_DIR="$ROOT/configs/shuffle"
WORKFLOW="${1:-$SHUFFLE_DIR/workflows/brute-force-response.json}"
MANAGER_CONF="$ROOT/configs/wazuh/config/wazuh_cluster/wazuh_manager.conf"
WAZUH_MANAGER_CONTAINER="${WAZUH_MANAGER_CONTAINER:-wazuh-wazuh.manager-1}"
WAZUH_MANAGER_COMPOSE_DIR="${WAZUH_MANAGER_COMPOSE_DIR:-$ROOT/configs/wazuh}"
TEST_IP="${SHUFFLE_TEST_IP:-198.51.100.73}"

cd "$SHUFFLE_DIR"
set -a
. ./.env
set +a

API="http://localhost:${BACKEND_PORT:-5001}"
FRONTEND="http://localhost:${FRONTEND_PORT:-3001}"
OS="https://localhost:9201"
AUTH="Authorization: Bearer $SHUFFLE_DEFAULT_APIKEY"
OS_AUTH="admin:${SHUFFLE_OPENSEARCH_PASSWORD}"

say() { printf '\n== %s\n' "$*"; }
fail() { printf 'ERRO: %s\n' "$*" >&2; exit 1; }

json_get() { curl -sS -H "$AUTH" "$1"; }
json_post() { curl -sS -X POST "$1" -H "$AUTH" -H 'Content-Type: application/json' --data-binary "$2"; }

say "Lendo usuário, organização e workflow"
USER_JSON="$(json_get "$API/api/v1/users" | jq -c '.[0]')"
USER_ID="$(printf '%s' "$USER_JSON" | jq -r .id)"
ORG_JSON="$(json_get "$API/api/v1/orgs" | jq -c '.[0]')"
ORG_ID="$(printf '%s' "$ORG_JSON" | jq -r .id)"
NAME="$(jq -r .name "$WORKFLOW")"
[ -n "$USER_ID" ] && [ "$USER_ID" != "null" ] || fail "usuário admin não encontrado"
[ -n "$ORG_ID" ] && [ "$ORG_ID" != "null" ] || fail "organização do Shuffle não encontrada"

WF_ID="$(json_get "$API/api/v1/workflows" |
  jq -r --arg n "$NAME" '.[]? | select(.name == $n) | .id' | head -1)"
if [ -z "$WF_ID" ]; then
  WF_ID="$(curl -sk -u "$OS_AUTH" -H 'Content-Type: application/json' \
    "$OS/workflow-000001/_search" \
    -d "{\"size\":1,\"query\":{\"term\":{\"name.keyword\":\"$NAME\"}}}" |
    jq -r '.hits.hits[0]._id // empty')"
fi

if [ -z "$WF_ID" ]; then
  say "Criando o workflow"
  python3 - "$WORKFLOW" "$ORG_ID" "$ORG_JSON" "$USER_ID" <<'PY'
import json, sys
path, org_id, org_json, owner = sys.argv[1], sys.argv[2], json.loads(sys.argv[3]), sys.argv[4]
wf = json.load(open(path))
wf["org_id"] = org_id
wf["execution_org"] = org_json
wf["owner"] = owner
json.dump(wf, open(path, "w"), indent=1, ensure_ascii=False)
PY
  RESP="$(json_post "$API/api/v1/workflows" "@$WORKFLOW")"
  WF_ID="$(printf '%s' "$RESP" | jq -r '.id // empty')"
  [ -n "$WF_ID" ] || fail "o POST do workflow não devolveu id: $RESP"
fi

say "Lendo trigger e branches do documento"
DOC="$(curl -sk -u "$OS_AUTH" "$OS/workflow-000001/_doc/$WF_ID")"
printf '%s' "$DOC" | jq -e '.found == true' >/dev/null || fail "workflow $WF_ID não está no índice workflow-000001"
TRIGGER="$(printf '%s' "$DOC" | jq -r '._source.triggers[0].id // empty')"
START="$(printf '%s' "$DOC" | jq -r '._source.start // empty')"
[ -n "$TRIGGER" ] && [ -n "$START" ] || fail "workflow sem trigger ou start"

BRANCHES="$(printf '%s' "$DOC" | jq -c --arg t "$TRIGGER" --arg s "$START" \
  '._source.branches | map(if .destination_id == $s then .source_id = $t else . end)')"
BODY="$(jq -cn --arg oid "$ORG_ID" --argjson org "$ORG_JSON" --arg uid "$USER_ID" --argjson br "$BRANCHES" \
  '{doc:{org_id:$oid, execution_org:$org, owner:$uid, branches:$br}}')"
curl -sk -u "$OS_AUTH" -X POST "$OS/workflow-000001/_update/$WF_ID" \
  -H 'Content-Type: application/json' --data-binary "$BODY" |
  jq -e '.result == "updated" or .result == "noop"' >/dev/null ||
  fail "não foi possível alinhar org, owner e branches do workflow"

say "Atualizando o JSON exportado"
python3 - "$WORKFLOW" "$WF_ID" "$ORG_ID" "$ORG_JSON" "$USER_ID" "$TRIGGER" "$START" "$FRONTEND" <<'PY'
import json, sys
path, wf_id, org_id, org_json, owner, trigger, start, frontend = sys.argv[1:9]
wf = json.load(open(path))
wf["id"] = wf_id
wf["org_id"] = org_id
wf["execution_org"] = json.loads(org_json)
wf["owner"] = owner
wf["triggers"][0]["id"] = trigger
for param in wf["triggers"][0].get("parameters", []):
    if param.get("name") == "url":
        param["value"] = f"{frontend}/api/v1/hooks/webhook_{trigger}"
    if param.get("name") == "tmp":
        param["value"] = f"webhook_{trigger}"
for branch in wf["branches"]:
    if branch.get("destination_id") == start:
        branch["source_id"] = trigger
json.dump(wf, open(path, "w"), indent=1, ensure_ascii=False)
PY

say "Registrando o webhook"
json_post "$API/api/v1/hooks/new" \
  "{\"type\":\"webhook\",\"id\":\"$TRIGGER\",\"name\":\"Webhook\",\"description\":\"Entrada do alerta do Wazuh\",\"workflow\":\"$WF_ID\",\"start\":\"$START\",\"environment\":\"onprem\"}" \
  >/dev/null || true

say "Reiniciando o backend para recarregar org e owner"
docker compose restart backend >/dev/null
login=false
for _ in $(seq 1 60); do
  login="$(curl -sS -m 5 -X POST "$API/api/v1/login" -H 'Content-Type: application/json' \
    -d "{\"username\":\"${SHUFFLE_DEFAULT_USERNAME}\",\"password\":\"${SHUFFLE_DEFAULT_PASSWORD}\"}" 2>/dev/null |
    jq -r .success 2>/dev/null || true)"
  [ "$login" = "true" ] && break
  sleep 5
done
[ "$login" = "true" ] || fail "backend não voltou a aceitar login"
"$ROOT/scripts/shuffle/start-stack.sh" >/dev/null

say "Atualizando a integração do Wazuh"
old_hook="$(grep -oE 'webhook_[0-9a-f-]+' "$MANAGER_CONF" | head -1 || true)"
if [ "$old_hook" != "webhook_$TRIGGER" ]; then
  sed -i -E "s#webhook_[0-9a-f-]+#webhook_$TRIGGER#g" "$MANAGER_CONF"
  (cd "$WAZUH_MANAGER_COMPOSE_DIR" && docker compose up -d --force-recreate wazuh.manager >/dev/null)
  for _ in $(seq 1 40); do
    docker exec "$WAZUH_MANAGER_CONTAINER" /var/ossec/bin/wazuh-control status 2>/dev/null |
      grep -q "wazuh-analysisd is running" && break
    sleep 3
  done
else
  printf 'hook do manager já aponta para %s\n' "webhook_$TRIGGER"
fi

say "Verificando o caminho do webhook até o AR"
RESP="$(curl -sS -X POST "$FRONTEND/api/v1/hooks/webhook_$TRIGGER" \
  -H 'Content-Type: application/json' \
  -d "{\"all_fields\":{\"rule\":{\"id\":\"100300\",\"level\":12,\"description\":\"import verification\"},\"data\":{\"srcip\":\"$TEST_IP\"},\"agent\":{\"name\":\"victim\"}}}")"
EXEC_ID="$(printf '%s' "$RESP" | jq -r '.execution_id // empty')"
[ -n "$EXEC_ID" ] || fail "o webhook não devolveu execution_id: $RESP"

status=""
blocked=""
for _ in $(seq 1 30); do
  status="$(json_get "$API/api/v1/workflows/$WF_ID/executions" |
    jq -r --arg e "$EXEC_ID" '.[]? | select(.execution_id == $e) | .status' | head -1)"
  blocked="$(json_get "$API/api/v1/workflows/$WF_ID/executions" |
    jq -r --arg e "$EXEC_ID" '.[]? | select(.execution_id == $e) | .results[]? | select(.action.label == "run_active_response") | .result | fromjson? | .message.status' | head -1)"
  [ "$status" = "FINISHED" ] && [ "$blocked" = "blocked" ] && break
  sleep 3
done
[ "$status" = "FINISHED" ] && [ "$blocked" = "blocked" ] ||
  fail "execução $EXEC_ID não confirmou o bloqueio (status=${status:-vazio}, blocked=${blocked:-vazio})"

say "Resumo"
printf 'workflow: %s (%s)\n' "$NAME" "$WF_ID"
printf 'trigger:  %s\n' "$TRIGGER"
printf 'execução: %s %s / %s\n' "$EXEC_ID" "$status" "$blocked"
printf 'teste:    %s (bloqueio de %s, expira em 180 s)\n' "$TEST_IP" "$TEST_IP"
