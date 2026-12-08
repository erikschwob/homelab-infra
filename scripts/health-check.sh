#!/usr/bin/env bash
# Quick health check for all critical services.
# Usage: NAS_HOST=<ip-or-name> bash health-check.sh

set -euo pipefail

NAS_HOST="${NAS_HOST:-nas.local}"
PASS=0; FAIL=0

check() {
    local name=$1 cmd=$2
    if eval "$cmd" &>/dev/null; then
        echo "  ✓ $name"
        PASS=$((PASS + 1))
    else
        echo "  ✗ $name"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Docker containers ==="
check "traefik"       "docker inspect traefik --format '{{.State.Running}}' | grep -q true"
check "authentik"     "docker inspect authentik --format '{{.State.Health.Status}}' | grep -q healthy"
check "immich"        "docker inspect immich-server --format '{{.State.Health.Status}}' | grep -q healthy"
check "homeassistant" "docker inspect homeassistant --format '{{.State.Running}}' | grep -q true"
check "grafana"       "curl -sf http://localhost:3800/api/health >/dev/null"
check "prometheus"    "curl -sf http://localhost:9090/-/healthy >/dev/null"

echo ""
echo "=== Storage ==="
check "NAS mount"     "mountpoint -q /mnt/nas"
check "NAS reachable" "ping -c1 -W2 \"$NAS_HOST\""

echo ""
echo "=== Network ==="
check "DNS resolution" "nslookup google.com 1.1.1.1 >/dev/null"

echo ""
echo "Result: $PASS passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
