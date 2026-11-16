#!/usr/bin/env bash
# Measures the SOC stack before and after a host reboot (T46).
# Usage:
#   scripts/checks/reboot-test.sh before
#   scripts/checks/reboot-test.sh after
#   scripts/checks/reboot-test.sh schedule   # requires sudo; installs a boot unit
#   scripts/checks/reboot-test.sh cleanup    # requires sudo; removes the unit
# The reboot itself is a separate action; `schedule` + the host reboot is the
# unattended path. `before`/`after` can be run without root.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STATE="${REBOOT_STATE:-/var/tmp/soc-reboot-before.txt}"
LOG="${REBOOT_LOG:-/var/tmp/soc-reboot-after.log}"
UNIT=soc-reboot-check.service
MODE="${1:-before}"

export LIBVIRT_DEFAULT_URI=qemu:///system

snapshot() {
  date -u +%FT%TZ
  docker ps --format '{{.Names}} {{.Status}}' | sort || true
  printf 'indexer '
  curl -sk -o /dev/null -w '%{http_code}\n' -u admin:SecretPassword https://localhost:9200/_cluster/health || true
  printf 'dashboard '
  curl -sk -o /dev/null -w '%{http_code}\n' https://localhost/ || true
  printf 'shuffle '
  curl -s -o /dev/null -w '%{http_code}\n' http://localhost:3001 || true
  docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l 2>/dev/null | grep victim || true
  virsh domstate victim 2>/dev/null || true
}

case "$MODE" in
  before)
    snapshot | tee "$STATE"
    printf '\nEstado salvo em %s. Agende e reinicie com:\n' "$STATE"
    printf '  sudo %s/scripts/checks/reboot-test.sh schedule\n' "$ROOT"
    printf '  sudo reboot\n'
    printf 'Depois do boot, leia %s ou rode "after".\n' "$LOG"
    ;;
  after)
    snapshot | tee -a "$LOG"
    printf '\nComparação com o estado anterior:\n'
    if [ -f "$STATE" ]; then diff -u "$STATE" "$LOG" || true; else echo "estado anterior ausente: $STATE"; fi
    ;;
  schedule)
    command -v systemd-run >/dev/null 2>&1 || { echo "systemd-run ausente" >&2; exit 1; }
    USER_NAME="$(id -un)"
    HOME_DIR="$HOME"
    sudo tee "/etc/systemd/system/$UNIT" >/dev/null <<EOF
[Unit]
Description=SOC/SIEM post-reboot check
After=docker.service libvirtd.service
Wants=docker.service

[Service]
Type=oneshot
User=$USER_NAME
Environment=HOME=$HOME_DIR
Environment=LIBVIRT_DEFAULT_URI=qemu:///system
SupplementaryGroups=docker libvirt kvm
ExecStart=$ROOT/scripts/checks/reboot-test.sh after
StandardOutput=append:$LOG
StandardError=append:$LOG

[Install]
WantedBy=multi-user.target
EOF
    sudo systemctl daemon-reload
    sudo systemctl enable "$UNIT"
    printf 'Unidade %s agendada. Reinicie com: sudo reboot\n' "$UNIT"
    printf 'Depois do boot: sudo systemctl status %s e cat %s\n' "$UNIT" "$LOG"
    ;;
  cleanup)
    sudo systemctl disable --now "$UNIT" 2>/dev/null || true
    sudo rm -f "/etc/systemd/system/$UNIT"
    sudo systemctl daemon-reload
    printf 'Unidade %s removida.\n' "$UNIT"
    ;;
  *)
    echo "uso: $0 before|after|schedule|cleanup" >&2
    exit 2
    ;;
esac
