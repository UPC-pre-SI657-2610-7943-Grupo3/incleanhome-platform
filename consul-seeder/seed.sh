#!/bin/sh
# Consul Seeder Script
# Loads every *.json file under /config-data into Consul KV under
# the key path `config/<filename-without-extension>`.
# Required env vars:
#   CONSUL_HTTP_ADDR  - URL of the Consul HTTP API (e.g. http://consul:8500)

set -e

CONFIG_DIR="${CONFIG_DIR:-/config-data}"
CONSUL_HTTP_ADDR="${CONSUL_HTTP_ADDR:-http://consul:8500}"

echo "================================================================"
echo " InCleanHome Consul Seeder"
echo "================================================================"
echo " Consul:  $CONSUL_HTTP_ADDR"
echo " Source:  $CONFIG_DIR"
echo "================================================================"

# Wait for Consul to be reachable (in case healthcheck still hasn't passed)
echo ""
echo "[*] Waiting for Consul to be ready..."
ATTEMPTS=0
MAX_ATTEMPTS=30
until curl -fs "$CONSUL_HTTP_ADDR/v1/status/leader" > /dev/null 2>&1; do
  ATTEMPTS=$((ATTEMPTS+1))
  if [ "$ATTEMPTS" -ge "$MAX_ATTEMPTS" ]; then
    echo "[!] Consul did not become ready after $MAX_ATTEMPTS attempts. Aborting."
    exit 1
  fi
  echo "    ... attempt $ATTEMPTS/$MAX_ATTEMPTS"
  sleep 2
done
echo "[+] Consul is reachable."
echo ""

# Iterate over each JSON file in the config directory
LOADED=0
FAILED=0

if [ ! -d "$CONFIG_DIR" ]; then
  echo "[!] Config directory not found: $CONFIG_DIR"
  exit 1
fi

for file in "$CONFIG_DIR"/*.json; do
  # Handle the case where there are no .json files
  if [ ! -f "$file" ]; then
    echo "[!] No JSON files found in $CONFIG_DIR"
    exit 1
  fi

  service_name=$(basename "$file" .json)
  key="config/$service_name"

  echo "[*] Loading $service_name ..."

  # Validate JSON first to fail fast on syntax errors
  if ! jq empty "$file" > /dev/null 2>&1; then
    echo "    [!] Invalid JSON in $file - skipping"
    FAILED=$((FAILED+1))
    continue
  fi

  # PUT to Consul KV
  HTTP_CODE=$(curl -s -o /tmp/consul-response.txt -w "%{http_code}" \
    --request PUT \
    --data-binary "@$file" \
    "$CONSUL_HTTP_ADDR/v1/kv/$key")

  if [ "$HTTP_CODE" = "200" ]; then
    echo "    [+] OK -> $key"
    LOADED=$((LOADED+1))
  else
    echo "    [!] FAILED (HTTP $HTTP_CODE) -> $key"
    cat /tmp/consul-response.txt
    echo ""
    FAILED=$((FAILED+1))
  fi
done

echo ""
echo "================================================================"
echo " Seeding complete."
echo "  Loaded: $LOADED"
echo "  Failed: $FAILED"
echo "================================================================"

if [ "$FAILED" -gt 0 ]; then
  exit 1
fi

# Verify by listing all loaded keys
echo ""
echo "[*] Final list of keys under config/:"
curl -s "$CONSUL_HTTP_ADDR/v1/kv/config/?keys" | jq -r '.[]' 2>/dev/null || true

exit 0
