#!/usr/bin/env bash
# Creates the response account on the victim with a dedicated SSH key and the
# firewall command allowed without password (T33). The private key stays on the
# SOC host, outside the repository.
set -euo pipefail

# shellcheck source=../attacks/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../attacks/lib.sh"

RESPONSE_USER="${RESPONSE_USER:-responder}"
KEY="${VICTIM_SSH_KEY:-$HOME/.ssh/victim_demo}"

if [ ! -f "$KEY" ]; then
  ssh-keygen -q -t ed25519 -N '' -C soc-response -f "$KEY"
  chmod 600 "$KEY"
fi

pubkey="$(cat "$KEY.pub")"
blockscript="$(base64 -w0 "$REPO_DIR/scripts/vm/block-ip.sh")"
arscript="$(base64 -w0 "$REPO_DIR/scripts/vm/block-ssh-ar.sh")"

{
  printf '%s\n' "set -e"
  printf '%s\n' "id $RESPONSE_USER >/dev/null 2>&1 || useradd -m -s /bin/bash $RESPONSE_USER"
  printf '%s\n' "usermod -L $RESPONSE_USER"
  printf '%s\n' "install -d -m 700 -o $RESPONSE_USER -g $RESPONSE_USER /home/$RESPONSE_USER/.ssh"
  printf '%s\n' "printf '%s\\n' '$pubkey' > /home/$RESPONSE_USER/.ssh/authorized_keys"
  printf '%s\n' "chown $RESPONSE_USER:$RESPONSE_USER /home/$RESPONSE_USER/.ssh/authorized_keys"
  printf '%s\n' "chmod 600 /home/$RESPONSE_USER/.ssh/authorized_keys"
  printf '%s\n' "echo '$blockscript' | base64 -d > /usr/local/sbin/block-ip"
  printf '%s\n' "chown root:root /usr/local/sbin/block-ip"
  printf '%s\n' "chmod 755 /usr/local/sbin/block-ip"
  printf '%s\n' "echo '$arscript' | base64 -d > /var/ossec/active-response/bin/block-ssh"
  printf '%s\n' "chown root:wazuh /var/ossec/active-response/bin/block-ssh"
  printf '%s\n' "chmod 750 /var/ossec/active-response/bin/block-ssh"
  printf '%s\n' "sed -i 's#<ca_verification>yes</ca_verification>#<ca_verification>no</ca_verification>#' /var/ossec/etc/ossec.conf"
  printf '%s\n' "printf '%s\\n' '$RESPONSE_USER ALL=(root) NOPASSWD: /usr/local/sbin/block-ip' > /etc/sudoers.d/soc-response"
  printf '%s\n' "chmod 440 /etc/sudoers.d/soc-response"
  printf '%s\n' "visudo -cf /etc/sudoers.d/soc-response"
  printf '%s\n' "systemctl restart wazuh-agent"
  printf '%s\n' "systemctl is-active wazuh-agent"
} | VICTIM_SSH_KEY="" victim_sudo_script

echo "key: $KEY"
echo "test: ssh -i $KEY $RESPONSE_USER@$VICTIM_IP 'sudo /usr/local/sbin/block-ip block 198.51.100.10'"
