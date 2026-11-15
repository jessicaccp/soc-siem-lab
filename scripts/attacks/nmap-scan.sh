#!/usr/bin/env bash
# Scans the victim VM with nmap (T24). The SYN scan needs NET_RAW, which the
# container has by default; the host network keeps the source IP fixed.
set -euo pipefail

# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
build_attacker

run_attacker nmap -sS -sV -Pn -T4 -p- "$VICTIM_IP"
