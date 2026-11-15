#!/usr/bin/env bash
# Wazuh active response script (T34): reads the alert on stdin and blocks SSH
# from the source IP for BLOCK_SECONDS, then removes the rule. Only tcp/22 is
# dropped so the agent keeps its connection to the manager.
set -euo pipefail

BLOCK_SECONDS="${BLOCK_SECONDS:-180}"
LOG=/var/ossec/logs/active-responses.log

IFS= read -r input || input=""
ip="$(printf '%s' "$input" | python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
    print(data.get("parameters", {}).get("alert", {}).get("data", {}).get("srcip", ""))
except Exception:
    print("")
')"
command="$(printf '%s' "$input" | python3 -c '
import json, sys
try:
    print(json.load(sys.stdin).get("command", ""))
except Exception:
    print("")
')"

if ! [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || [ "$ip" = "127.0.0.1" ]; then
  echo "$(date -Is) block-ssh: invalid srcip '$ip' command '$command'" >>"$LOG"
  exit 0
fi

case "$command" in
  add)
    iptables -C INPUT -s "$ip" -p tcp --dport 22 -j DROP 2>/dev/null ||
      iptables -I INPUT 1 -s "$ip" -p tcp --dport 22 -j DROP
    setsid sh -c "sleep $BLOCK_SECONDS; iptables -D INPUT -s '$ip' -p tcp --dport 22 -j DROP" \
      >/dev/null 2>&1 &
    echo "$(date -Is) block-ssh: added for $ip, expires in ${BLOCK_SECONDS}s" >>"$LOG"
    ;;
  delete)
    iptables -D INPUT -s "$ip" -p tcp --dport 22 -j DROP 2>/dev/null || true
    echo "$(date -Is) block-ssh: removed for $ip" >>"$LOG"
    ;;
  *)
    echo "$(date -Is) block-ssh: ignoring command '$command'" >>"$LOG"
    ;;
esac
