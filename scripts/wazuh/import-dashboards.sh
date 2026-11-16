#!/usr/bin/env bash
# Imports the dashboard saved objects (T30, T31, T37) into a running Wazuh
# dashboard. Uses the indexer admin credentials from configs/wazuh/.env; the
# dashboard login is the same user.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DASHBOARD_URL="${WAZUH_DASHBOARD_URL:-https://localhost}"
DASHBOARD_USER="${WAZUH_DASHBOARD_USER:-admin}"

set -a
. "$REPO_DIR/configs/wazuh/.env"
set +a
DASHBOARD_PASSWORD="${WAZUH_DASHBOARD_PASSWORD:-$INDEXER_PASSWORD}"

shopt -s nullglob
files=("$@")
[ ${#files[@]} -gt 0 ] || files=("$REPO_DIR"/configs/wazuh/dashboards/*.ndjson)

for file in "${files[@]}"; do
  echo "importing $(basename "$file")"
  resp="$(curl -sk -u "$DASHBOARD_USER:$DASHBOARD_PASSWORD" -X POST \
    "$DASHBOARD_URL/api/saved_objects/_import?overwrite=true" \
    -H 'osd-xsrf: true' -F "file=@$file")"
  printf '%s\n' "$resp" | jq -c '{success, errors}'
  printf '%s\n' "$resp" | jq -e '.success == true' >/dev/null ||
    { echo "import failed for $file" >&2; exit 1; }
done
