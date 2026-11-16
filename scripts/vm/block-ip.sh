#!/usr/bin/env bash
# Blocks or unblocks SSH from one source IP on the victim (T33).
# Only tcp/22 is dropped: the Wazuh agent connection to the manager stays up, so
# the manager can still send the active response that removes the block.
set -euo pipefail

action="${1:-}"
ip="${2:-}"

if ! [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "usage: block-ip block|unblock <ipv4>" >&2
  exit 2
fi
IFS=. read -r -a octets <<<"$ip"
for octet in "${octets[@]}"; do
  if [ "$octet" -gt 255 ]; then
    echo "invalid IPv4 octet: $octet" >&2
    exit 2
  fi
done
if [ "$ip" = "127.0.0.1" ]; then
  echo "refusing to block loopback" >&2
  exit 2
fi

case "$action" in
  block)
    iptables -C INPUT -s "$ip" -p tcp --dport 22 -j DROP 2>/dev/null ||
      iptables -I INPUT 1 -s "$ip" -p tcp --dport 22 -j DROP
    ;;
  unblock)
    iptables -D INPUT -s "$ip" -p tcp --dport 22 -j DROP 2>/dev/null || true
    ;;
  *)
    echo "usage: block-ip block|unblock <ipv4>" >&2
    exit 2
    ;;
esac

echo "$(date -Is) $action $ip" >>/var/log/block-ip.log
echo "ssh $action for $ip"
