#!/usr/bin/env bash
# shellcheck disable=SC2034
# Smoke test of the SOC/SIEM lab (C09). It does not run the hydra demo; it checks
# the stack, the agent, the custom rules and one synthetic SOAR execution.
set -euo pipefail

# libvirt traduz os rótulos; as verificações abaixo leem o texto em inglês.
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TEST_IP="${SMOKE_TEST_IP:-198.51.100.99}"
SMOKE_VM="${SMOKE_VM:-victim}"
MANAGER="$(docker ps --format '{{.Names}}' | grep -m1 'wazuh.manager' || true)"
WF_FILE="$ROOT/configs/shuffle/workflows/brute-force-response.json"
WF_ID="$(jq -r .id "$WF_FILE")"
TRIGGER="$(grep -oE 'webhook_[0-9a-f-]+' "$ROOT/configs/wazuh/config/wazuh_cluster/wazuh_manager.conf" | head -1 | sed 's/^webhook_//')"

cd "$ROOT/configs/shuffle"
set -a
. ./.env
set +a
API="http://localhost:${BACKEND_PORT:-5001}"
FRONTEND="http://localhost:${FRONTEND_PORT:-3001}"
AUTH="Authorization: Bearer $SHUFFLE_DEFAULT_APIKEY"

fail=0
check() { if eval "$2"; then printf 'ok   %s\n' "$1"; else printf 'FAIL %s\n' "$1"; fail=1; fi; }

printf '\n== Estrutura e serviços\n'
for d in configs/wazuh configs/suricata configs/shuffle; do
  check "compose config $d" "cd '$ROOT/$d' && docker compose config -q"
done
for name in wazuh.manager wazuh.indexer wazuh.dashboard shuffle-frontend shuffle-backend shuffle-orborus shuffle-opensearch; do
  check "container $name" "docker ps --format '{{.Names}}' | grep -qx '$name' || docker ps --format '{{.Names}}' | grep -q \"$name\""
done
check "vm $SMOKE_VM running" "LIBVIRT_DEFAULT_URI=qemu:///system virsh domstate \"$SMOKE_VM\" | grep -c running >/dev/null"

printf '\n== Endpoints\n'
check "indexer 200" "curl -sk -o /dev/null -w '%{http_code}' -u admin:SecretPassword https://localhost:9200/_cluster/health | grep -qx 200"
check "dashboard 302" "curl -sk -o /dev/null -w '%{http_code}' https://localhost/ | grep -qx 302"
check "shuffle frontend 200" "curl -s -o /dev/null -w '%{http_code}' '$FRONTEND' | grep -qx 200"
check "shuffle backend login" "curl -s -X POST '$API/api/v1/login' -H 'Content-Type: application/json' -d '{\"username\":\"$SHUFFLE_DEFAULT_USERNAME\",\"password\":\"$SHUFFLE_DEFAULT_PASSWORD\"}' | jq -e '.success == true' >/dev/null"
check "agent victim Active" "docker exec '$MANAGER' /var/ossec/bin/agent_control -l 2>/dev/null | grep -q 'victim.*Active'"

printf '\n== Regras custom\n'
out="$(docker exec -i "$MANAGER" /var/ossec/bin/wazuh-logtest 2>&1 <<'EOF'
2026-11-16T02:00:01.000000+00:00 victim sshd[9001]: Failed password for victim from 192.168.122.9 port 9001 ssh2
2026-11-16T02:00:02.000000+00:00 victim sshd[9002]: Failed password for victim from 192.168.122.9 port 9002 ssh2
2026-11-16T02:00:03.000000+00:00 victim sshd[9003]: Failed password for victim from 192.168.122.9 port 9003 ssh2
2026-11-16T02:00:04.000000+00:00 victim sshd[9004]: Failed password for victim from 192.168.122.9 port 9004 ssh2
2026-11-16T02:00:05.000000+00:00 victim sshd[9005]: Failed password for victim from 192.168.122.9 port 9005 ssh2
EOF
)"
check "100300 level 12" "printf '%s' \"\$out\" | grep -A2 \"id: '100300'\" | grep -q \"level: '12'\""

out="$(docker exec -i "$MANAGER" /var/ossec/bin/wazuh-logtest 2>&1 <<'EOF'
2026-11-16T02:01:01.000000+00:00 victim sshd[9101]: Invalid user ghost from 192.168.122.10 port 9101
2026-11-16T02:01:02.000000+00:00 victim sshd[9102]: Invalid user ghost from 192.168.122.10 port 9102
2026-11-16T02:01:03.000000+00:00 victim sshd[9103]: Invalid user ghost from 192.168.122.10 port 9103
2026-11-16T02:01:04.000000+00:00 victim sshd[9104]: Invalid user ghost from 192.168.122.10 port 9104
2026-11-16T02:01:05.000000+00:00 victim sshd[9105]: Invalid user ghost from 192.168.122.10 port 9105
EOF
)"
check "100301 level 12" "printf '%s' \"\$out\" | grep -A2 \"id: '100301'\" | grep -q \"level: '12'\""

out="$(docker exec -i "$MANAGER" /var/ossec/bin/wazuh-logtest 2>&1 <<'EOF'
2026-11-16T02:02:01.000000+00:00 victim sshd[9201]: Accepted password for victim from 192.168.122.1 port 9201 ssh2
2026-11-16T02:02:02.000000+00:00 victim sshd[9202]: Accepted password for responder from 192.168.122.1 port 9202 ssh2
EOF
)"
check "100310 level 6 para victim" "printf '%s' \"\$out\" | grep -A2 \"id: '100310'\" | grep -q \"level: '6'\""
check "100310 nao dispara para responder" "! printf '%s' \"\$out\" | grep -q \"id: '100310'\" || [ \$(printf '%s' \"\$out\" | grep -c \"id: '100310'\") -eq 1 ]"

printf '\n== Portas\n'
for p in 1514 1515 55000; do
  check "192.168.122.1:$p" "ss -ltn 2>/dev/null | grep -q '192.168.122.1:$p '"
done
for p in 443 3001 5001 9201; do
  check "127.0.0.1:$p" "ss -ltn 2>/dev/null | grep -q '127.0.0.1:$p '"
done

printf '\n== Fluxo SOAR sintético\n'
before=$(docker ps -a --format '{{.Names}}' | grep -cE 'Shuffle-Tools|worker-|shuffle-subflow' || true)
resp="$(docker exec "$MANAGER" sh -c "curl -s -X POST http://shuffle-frontend/api/v1/hooks/webhook_$TRIGGER -H 'Content-Type: application/json' -d '{\"all_fields\":{\"rule\":{\"id\":\"100300\",\"level\":12,\"description\":\"smoke\"},\"data\":{\"srcip\":\"$TEST_IP\"},\"agent\":{\"name\":\"victim\"}}}'")"
exec_id="$(printf '%s' "$resp" | jq -r '.execution_id // empty')"
check "webhook devolve execution_id" "[ -n '$exec_id' ]"
status=""
blocked=""
for _ in $(seq 1 30); do
  list="$(curl -s -H "$AUTH" "$API/api/v1/workflows/$WF_ID/executions")"
  status="$(printf '%s' "$list" | jq -r --arg e "$exec_id" '.[]? | select(.execution_id == $e) | .status' | head -1)"
  blocked="$(printf '%s' "$list" | jq -r --arg e "$exec_id" '.[]? | select(.execution_id == $e) | .results[]? | select(.action.label == "run_active_response") | .result | fromjson? | .message.status' | head -1)"
  [ "$status" = "FINISHED" ] && [ "$blocked" = "blocked" ] && break
  sleep 3
done
check "execução FINISHED" "[ '$status' = 'FINISHED' ]"
check "AR blocked" "[ '$blocked' = 'blocked' ]"

for filter in 'name=Shuffle-Tools' 'name=worker-' 'name=shuffle-subflow'; do
  docker ps -aq --filter "$filter" | xargs -r docker rm -f >/dev/null 2>&1 || true
done
after=$(docker ps -a --format '{{.Names}}' | grep -cE 'Shuffle-Tools|worker-|shuffle-subflow' || true)
printf 'workers antes: %s; depois: %s (o subflow de health pode reaparecer)\n' "$before" "$after"

if [ "$fail" -ne 0 ]; then
  printf '\nSmoke com falhas\n' >&2
  exit 1
fi
printf '\nSmoke ok; teste %s bloqueado por 180 s\n' "$TEST_IP"
