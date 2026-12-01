#!/usr/bin/env bash
# Runs the full clone test (T49) against the current victim VM.
#
# The current stack and the victim VM stay untouched in terms of data: the
# clone uses a new Docker project (socclean), a new network and a new Shuffle
# database. The victim agent keeps its key; the key is copied from the current
# Wazuh volume into the clone manager volume. The current stack is stopped while
# the clone runs and is restored at the end, including on failure.
#
# Usage:
#   scripts/checks/clone-run.sh --dry-run
#   scripts/checks/clone-run.sh
#   KEEP_CLONE=1 scripts/checks/clone-run.sh   # keep the clone for inspection
set -euo pipefail

# libvirt traduz os rótulos; as verificações abaixo leem o texto em inglês.
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CLONE_DIR="${CLONE_DIR:-/tmp/soc-clone-run}"
VM_NAME="${VM_NAME:-victim}"
CLONE_WAZUH_PROJECT="${CLONE_WAZUH_PROJECT:-socclean}"
CLONE_WAZUH_NETWORK="${CLONE_WAZUH_NETWORK:-socclean_default}"
CURRENT_WAZUH_ETC_VOLUME="${CURRENT_WAZUH_ETC_VOLUME:-wazuh_wazuh_etc}"
CLONE_MANAGER="${CLONE_MANAGER:-socclean-wazuh.manager-1}"
CLONE_SHUFFLE_PROJECT="${CLONE_SHUFFLE_PROJECT:-shuffleclean}"
WITH_PCAP="${WITH_PCAP:-1}"
DRY_RUN="${DRY_RUN:-0}"
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1
LOG="${CLONE_LOG:-/var/tmp/soc-clone-run.log}"
STOPPED=0
exec > >(tee -a "$LOG") 2>&1
KEEP_CLONE="${KEEP_CLONE:-0}"

say() { printf '\n== %s\n' "$*"; }
run() { printf '+ %s\n' "$*"; [ "$DRY_RUN" = "1" ] || "$@"; }
export LIBVIRT_DEFAULT_URI=qemu:///system

preflight() {
  say "Preflight"
  command -v docker >/dev/null || { echo "docker ausente" >&2; exit 1; }
  command -v virsh >/dev/null || { echo "virsh ausente" >&2; exit 1; }
  [ -d "$ROOT/.git" ] || { echo "não é um repositório git: $ROOT" >&2; exit 1; }
  virsh domstate "$VM_NAME" | grep -c running >/dev/null || { echo "VM $VM_NAME não está rodando" >&2; exit 1; }
  docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l 2>/dev/null | grep -c 'victim.*Active' >/dev/null ||
    { echo "agente victim não está Active no manager atual" >&2; exit 1; }
  docker volume inspect "$CURRENT_WAZUH_ETC_VOLUME" >/dev/null 2>&1 ||
    { echo "volume $CURRENT_WAZUH_ETC_VOLUME ausente" >&2; exit 1; }
  for f in configs/wazuh/.env configs/suricata/.env configs/shuffle/.env; do
    [ -f "$ROOT/$f" ] || { echo "arquivo ausente: $f" >&2; exit 1; }
  done
  printf 'clone: %s\n' "$CLONE_DIR"
}

clone_repo() {
  say "Clonando o repositório e preparando os certificados"
  run rm -rf "$CLONE_DIR"
  run git clone -q "$ROOT" "$CLONE_DIR"
  for d in wazuh suricata shuffle; do run cp "$ROOT/configs/$d/.env" "$CLONE_DIR/configs/$d/.env"; done
  run rm -rf "$CLONE_DIR/assets/pcaps"
  run ln -s "$ROOT/assets/pcaps" "$CLONE_DIR/assets/pcaps"
  run bash -c "cd '$CLONE_DIR/configs/wazuh' && docker compose -f generate-indexer-certs.yml run --rm generator >/dev/null"
}

copy_agent_key() {
  say "Copiando a chave do agente para o manager do clone"
  run docker volume create "${CLONE_WAZUH_PROJECT}_wazuh_etc"
  run docker run --rm -v "$CURRENT_WAZUH_ETC_VOLUME:/from:ro" -v "${CLONE_WAZUH_PROJECT}_wazuh_etc:/to" alpine \
    sh -c 'cp /from/client.keys /to/client.keys; chown 999:999 /to/client.keys; chmod 640 /to/client.keys'
}

stop_current() {
  say "Parando a stack atual"
  [ "$DRY_RUN" = "1" ] && return 0
  STOPPED=1
  run bash -c "cd '$ROOT/configs/shuffle' && docker compose down"
  run bash -c "cd '$ROOT/configs/suricata' && docker compose down"
  run bash -c "cd '$ROOT/configs/wazuh' && docker compose down"
}

start_clone_wazuh() {
  say "Subindo o Wazuh do clone"
  run bash -c "cd '$CLONE_DIR/configs/wazuh' && COMPOSE_PROJECT_NAME=$CLONE_WAZUH_PROJECT docker compose up -d"
  for _ in $(seq 1 60); do
    [ "$DRY_RUN" = "1" ] && break
    code="$(curl -sk -o /dev/null -w '%{http_code}' -u admin:SecretPassword https://localhost:9200/_cluster/health || true)"
    [ "$code" = "200" ] && break
    sleep 5
  done
  for _ in $(seq 1 40); do
    [ "$DRY_RUN" = "1" ] && break
    code="$(curl -sk -o /dev/null -w '%{http_code}' https://localhost/ || true)"
    [ "$code" = "302" ] && break
    sleep 5
  done
  for _ in $(seq 1 40); do
    [ "$DRY_RUN" = "1" ] && break
    docker exec "$CLONE_MANAGER" /var/ossec/bin/agent_control -l 2>/dev/null | grep -q 'victim.*Active' && break
    sleep 5
  done
}

start_clone_suricata() {
  say "Subindo o Suricata do clone"
  run bash -c "cd '$CLONE_DIR/configs/suricata' && docker compose up -d"
}

start_clone_shuffle() {
  say "Subindo o Shuffle do clone"
  run tee "$CLONE_DIR/configs/shuffle/docker-compose.override.yml" >/dev/null <<EOF
networks:
  wazuh:
    external: true
    name: $CLONE_WAZUH_NETWORK
EOF
  run bash -c "cd '$CLONE_DIR' && COMPOSE_PROJECT_NAME=$CLONE_SHUFFLE_PROJECT WAZUH_NETWORK=$CLONE_WAZUH_NETWORK scripts/shuffle/start-stack.sh"
}

import_workflow() {
  say "Importando o workflow no Shuffle do clone"
  run bash -c "cd '$CLONE_DIR' && COMPOSE_PROJECT_NAME=$CLONE_WAZUH_PROJECT WAZUH_MANAGER_COMPOSE_DIR='$CLONE_DIR/configs/wazuh' WAZUH_MANAGER_CONTAINER=$CLONE_MANAGER WAZUH_NETWORK=$CLONE_WAZUH_NETWORK scripts/shuffle/import-workflow.sh"
}

run_smoke() {
  say "Rodando o smoke do clone"
  run bash -c "cd '$CLONE_DIR' && SMOKE_VM='$VM_NAME' scripts/checks/smoke.sh"
}

run_pcap() {
  [ "$WITH_PCAP" = "1" ] || return 0
  say "Rodando o replay do pcap no Suricata do clone"
  run docker exec suricata rm -f /var/log/suricata/replay/eve-alerts.json /var/log/suricata/replay/eve.json
  run docker exec suricata suricata -r /pcaps/botnet-capture-20110810-neris.pcap -l /var/log/suricata/replay -k none \
    --set vars.address-groups.HOME_NET=147.32.84.0/24
  [ "$DRY_RUN" = "1" ] || sleep 30
  printf '%s\n' 'alertas no clone:'
  curl -sk -u admin:SecretPassword -H 'Content-Type: application/json' 'https://localhost:9200/wazuh-alerts-*/_search' \
    -d '{"size":0,"aggs":{"rules":{"terms":{"field":"rule.id","size":6}}},"query":{"range":{"@timestamp":{"gte":"now-5m"}}}}' |
    jq -r '.hits.total.value, (.aggregations.rules.buckets[] | "\(.key) \(.doc_count)")'
}

restore() {
  [ "$DRY_RUN" = "1" ] && return 0
  [ "$STOPPED" = "1" ] || return 0
  [ "$KEEP_CLONE" = "1" ] && { printf 'clone mantido em %s; stack atual parada\n' "$CLONE_DIR"; return 0; }
  say "Removendo o clone e restaurando a stack atual"
  set +e
  (cd "$CLONE_DIR/configs/shuffle" && COMPOSE_PROJECT_NAME=$CLONE_SHUFFLE_PROJECT docker compose down -v) >/dev/null 2>&1
  (cd "$CLONE_DIR/configs/wazuh" && COMPOSE_PROJECT_NAME=$CLONE_WAZUH_PROJECT docker compose down -v) >/dev/null 2>&1
  (cd "$CLONE_DIR/configs/suricata" && docker compose down) >/dev/null 2>&1
  (cd "$ROOT/configs/wazuh" && docker compose up -d) >/dev/null 2>&1
  (cd "$ROOT" && WAZUH_NETWORK=wazuh_default scripts/shuffle/start-stack.sh) >/dev/null 2>&1
  (cd "$ROOT/configs/suricata" && docker compose up -d) >/dev/null 2>&1
  for _ in $(seq 1 40); do
    docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l 2>/dev/null | grep -q 'victim.*Active' && break
    sleep 5
  done
  rm -rf "$CLONE_DIR"
  set -e
  printf 'stack atual restaurada\n'
}
trap restore EXIT

preflight
clone_repo
copy_agent_key
stop_current
start_clone_wazuh
start_clone_suricata
start_clone_shuffle
import_workflow
run_smoke
run_pcap
say "Clone concluído; o log fica em $LOG"
