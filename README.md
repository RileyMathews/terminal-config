# forgebot E2E Bind-Host Test

## Issue #4: forgebot e2e bind-host test 1773110505

### Purpose
This test verifies forgebot's webhook functionality when bound to `0.0.0.0` (all network interfaces) over a Tailscale network (tailnet).

### Configuration

#### Bind Host Setting
- **Host**: `0.0.0.0` (all interfaces)
- **Port**: Configurable via `FORGEBOT_PORT` (default: 3000)
- **Network**: Tailscale tailnet

#### Environment Variables
```bash
FORGEBOT_BIND_HOST=0.0.0.0    # Bind to all interfaces
FORGEBOT_PORT=3000            # Webhook port
```

### Test Script

Run the test script to validate the configuration:

```bash
chmod +x test-bind-host.sh
./test-bind-host.sh
```

### Verification Steps

1. **Network Binding**: Confirm forgebot listens on 0.0.0.0
2. **Tailnet Access**: Verify webhook URLs are accessible via tailnet
3. **Issue-to-PR Flow**: Test complete workflow from issue comment to PR creation

### Expected Results

- Webhooks successfully received on `http://<tailnet-ip>:3000`
- Issue comments trigger plan/execute workflow
- PR creation completes without errors

### Notes

- Binding to 0.0.0.0 exposes forgebot to all network interfaces
- Ensure firewall rules allow traffic on the configured port
- Tailscale provides secure access without exposing to public internet
