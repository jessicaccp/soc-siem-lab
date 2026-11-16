# shellcheck shell=bash
# Helpers shared by the attack scripts (T24, T29).
# Sourced, not executed.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ATTACKER_IMAGE="${ATTACKER_IMAGE:-soc-siem/attacker}"
VICTIM_IP="${VICTIM_IP:-192.168.122.50}"
VICTIM_USER="${VICTIM_USER:-victim}"
VICTIM_PASSWORD="${VICTIM_PASSWORD:-victim123}"
VICTIM_SSH_KEY="${VICTIM_SSH_KEY:-$HOME/.ssh/victim_demo}"
RESPONSE_USER="${RESPONSE_USER:-responder}"

build_attacker() {
  if ! docker image inspect "$ATTACKER_IMAGE" >/dev/null 2>&1; then
    docker build -q -t "$ATTACKER_IMAGE" -f "$REPO_DIR/scripts/attacks/attacker.dockerfile" "$REPO_DIR"
  fi
}

run_attacker() {
  docker run --rm --network host -v "$REPO_DIR/scripts/attacks:/repo/scripts/attacks:ro" \
    "$ATTACKER_IMAGE" "$@"
}

# The SSH key from T33 is used when present; until then the lab password is the
# intended weakness (T19), supplied through the ssh askpass helper.
victim_ssh() {
  local askpass rc
  if [ "$VICTIM_USER" = "$RESPONSE_USER" ] && [ -f "$VICTIM_SSH_KEY" ]; then
    ssh -i "$VICTIM_SSH_KEY" -o IdentitiesOnly=yes -o StrictHostKeyChecking=no \
      -o UserKnownHostsFile=/dev/null -o BatchMode=yes "$VICTIM_USER@$VICTIM_IP" "$@"
    return
  fi
  askpass="$(mktemp)"
  printf '#!/bin/sh\necho %s\n' "$VICTIM_PASSWORD" >"$askpass"
  chmod 700 "$askpass"
  SSH_ASKPASS="$askpass" SSH_ASKPASS_REQUIRE=force DISPLAY=:0 setsid -w \
    ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o PreferredAuthentications=password -o PubkeyAuthentication=no \
    "$VICTIM_USER@$VICTIM_IP" "$@"
  rc=$?
  rm -f "$askpass"
  return "$rc"
}

# Runs a command on the victim as the response account, authenticated by key.
victim_response_ssh() {
  VICTIM_USER="$RESPONSE_USER" victim_ssh "$@"
}

# Runs a root script from stdin on the victim through sudo over ssh.
victim_sudo_script() {
  { printf '%s\n' "$VICTIM_PASSWORD"; cat; } | victim_ssh 'sudo -S bash -s'
}
