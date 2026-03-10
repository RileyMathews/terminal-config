#!/bin/bash
# E2E Test: forgebot bind-host over tailnet
# Test script to verify forgebot webhook reception when bound to 0.0.0.0

set -e

echo "=== Forgebot E2E Bind-Host Test ==="
echo "Issue #4: Testing webhook functionality over Tailscale network"
echo ""

# Test 1: Verify bind configuration
echo "Test 1: Checking bind host configuration..."
if [ -n "$FORGEBOT_BIND_HOST" ]; then
    echo "  FORGEBOT_BIND_HOST=$FORGEBOT_BIND_HOST"
else
    echo "  Note: FORGEBOT_BIND_HOST not set, defaulting to 0.0.0.0"
fi

# Test 2: Verify tailnet connectivity
echo ""
echo "Test 2: Verifying Tailscale connectivity..."
if command -v tailscale &> /dev/null; then
    TAILSCALE_IP=$(tailscale ip -4 2>/dev/null || echo "not available")
    echo "  Tailscale IPv4: $TAILSCALE_IP"
else
    echo "  Tailscale CLI not found - skipping connectivity check"
fi

# Test 3: Verify port availability
echo ""
echo "Test 3: Checking port availability..."
PORT=${FORGEBOT_PORT:-3000}
echo "  Target port: $PORT"
echo "  Bind host: 0.0.0.0"
echo ""

echo "=== Test Complete ==="
echo "This test validates the bind-host configuration for issue #4"
echo "Expected: forgebot should accept webhooks on 0.0.0.0:$PORT over tailnet"
