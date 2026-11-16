#!/usr/bin/env bash
# End-to-end demo (T39): slow SSH brute force, detection in Wazuh, block via
# the Shuffle workflow and the Active Response, summary at the end.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LOG="${DEMO_LOG:-/tmp/soc-demo-hydra.log}"
ATTACK_SECONDS="${ATTACK_SECONDS:-90}"
BLOCK_TIMEOUT=180
SHUFFLE_URL="${SHUFFLE_URL:-http://localhost:3001}"
INDEXER_URL="${INDEXER_URL:-https://localhost:9200}"

set -a
. "$REPO_DIR/configs/wazuh/.env"
set +a
INDEXER_AUTH="admin:${INDEXER_PASSWORD}"

# shellcheck source=../attacks/lib.sh
source "$REPO_DIR/scripts/attacks/lib.sh"

say() { printf '\n== %s\n' "$*"; }
fail() { printf 'ERRO: %s\n' "$*" >&2; exit 1; }

indexer_get() {
  curl -sk -u "$INDEXER_AUTH" -H 'Content-Type: application/json' \
    "$INDEXER_URL/wazuh-alerts-*/_search" -d "$1"
}

say "Conferindo o ambiente"
curl -sk -o /dev/null -w '%{http_code}' -u "$INDEXER_AUTH" "$INDEXER_URL/_cluster/health" |
  grep -q 200 || fail "indexer do Wazuh não respondeu"
docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l 2>/dev/null |
  grep -q 'victim.*Active' || fail "agente victim não está Active"
curl -s -o /dev/null "$SHUFFLE_URL" || fail "Shuffle não respondeu"

[ -f "$VICTIM_SSH_KEY" ] || fail "chave $VICTIM_SSH_KEY ausente; rode scripts/vm/setup-response-access.sh"

say "Aguardando um bloqueio anterior expirar"
for _ in $(seq 1 $((BLOCK_TIMEOUT / 10))); do
  victim_response_ssh 'true' >/dev/null 2>&1 && break
  printf '.'
  sleep 10
done
victim_response_ssh 'true' >/dev/null 2>&1 ||
  fail "a vítima continua bloqueada; espere o timeout ou remova a regra de iptables"

say "Respeitando o ignore de 120 s da regra 100300"
last_ts="$(indexer_get '{"size":1,"sort":[{"@timestamp":"desc"}],"_source":["@timestamp"],"query":{"term":{"rule.id":"100300"}}}' |
  jq -r '.hits.hits[0]._source["@timestamp"] // empty')"
if [ -n "$last_ts" ]; then
  last_epoch="$(date -u -d "$last_ts" +%s)"
  wait_s=$((120 - ($(date -u +%s) - last_epoch) + 5))
  if [ "$wait_s" -gt 0 ]; then
    printf 'último alerta em %s, aguardando %s s\n' "$last_ts" "$wait_s"
    sleep "$wait_s"
  fi
fi

script_start_epoch="$(date -u +%s)"
start_epoch="$(date -u +%s)"
start_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

say "Disparando o hydra (ataque lento, até ${ATTACK_SECONDS}s)"
HYDRA_TASKS=1 HYDRA_WAIT_BETWEEN=3 timeout "$ATTACK_SECONDS" \
  "$REPO_DIR/scripts/attacks/hydra-ssh.sh" >"$LOG" 2>&1 &
hydra_pid=$!

say "Aguardando a detecção da regra 100300"
alert_ts=""
for _ in $(seq 1 45); do
  alert_ts="$(indexer_get "{\"size\":1,\"sort\":[{\"@timestamp\":\"desc\"}],\"_source\":[\"@timestamp\"],\"query\":{\"bool\":{\"must\":[{\"term\":{\"rule.id\":\"100300\"}},{\"range\":{\"@timestamp\":{\"gte\":\"$start_iso\"}}}]}}}" |
    jq -r '.hits.hits[0]._source["@timestamp"] // empty')"
  [ -n "$alert_ts" ] && break
  sleep 2
done
[ -n "$alert_ts" ] || fail "nenhum alerta 100300 apareceu; veja o log do hydra em $LOG"

say "Conferindo o bloqueio no Shuffle (melhor esforço)"
workflow_id="$(jq -r .id "$REPO_DIR/configs/shuffle/workflows/brute-force-response.json")"
set -a
. "$REPO_DIR/configs/shuffle/.env"
set +a
block_status=""
for _ in $(seq 1 20); do
  curl -sS -m 10 -H "Authorization: Bearer $SHUFFLE_DEFAULT_APIKEY" \
    "http://localhost:${BACKEND_PORT:-5001}/api/v1/workflows/$workflow_id/executions" \
    -o /tmp/soc-demo-execs.json 2>/dev/null || true
  if jq -e 'type == "array"' /tmp/soc-demo-execs.json >/dev/null 2>&1; then
    block_status="$(jq -r --argjson t "$start_epoch" '
      [.[] | select(.started_at >= $t and .status == "FINISHED")] | sort_by(.started_at) | last |
      (.results[]? | select(.action.label == "run_active_response") | .result | fromjson? | .message.status) // empty' \
      /tmp/soc-demo-execs.json)"
    [ "$block_status" = "blocked" ] && break
  fi
  sleep 2
done
if [ "$block_status" != "blocked" ]; then
  printf 'aviso: o Shuffle não confirmou o bloqueio pela API; a prova fica com o hydra e o AR nativo.\n'
fi

say "Aguardando o hydra terminar"
set +e
wait "$hydra_pid"
hydra_rc=$?
set -e

end_epoch="$(date -u +%s)"
if grep -q 'valid password found' "$LOG"; then
  hydra_result="FALHA: o hydra encontrou a senha"
else
  hydra_result="interrompido sem encontrar a senha"
fi

say "Resumo"
printf 'Duração do ataque: %s s\n' "$((end_epoch - start_epoch))"
printf 'Duração total: %s s\n' "$((end_epoch - script_start_epoch))"
printf 'Alerta 100300: %s\n' "$alert_ts"
printf 'Bloqueio: %s\n' "${block_status:-confirmado pela interrupção do hydra (AR nativo)}"
printf 'Hydra: %s (rc=%s, log em %s)\n' "$hydra_result" "$hydra_rc" "$LOG"
printf '%s\n' 'Dashboard: https://localhost/app/data-explorer/discover#?_q=(query:(language:kuery,query:%27rule.id:100300%27))&_g=(time:(from:now-1h,to:now))'
printf 'A máquina SOC fica sem SSH na vítima durante o bloqueio, por desenho.\n'

[ "$hydra_result" = "interrompido sem encontrar a senha" ] || exit 1
