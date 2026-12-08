# Architecture Overview

## Host

- Ubuntu Server LTS, x86_64
- Docker + Docker Compose (single-node)
- NFS mount to Synology NAS for bulk storage

## Network layout

```
Internet
    │
    ▼
Cloudflare DNS (DNS-only, no proxy)
    │  *.yourdomain.com → YOUR_PUBLIC_IP
    ▼
Router (port-forward 80+443)
    │
    ▼
Traefik (reverse proxy + Let's Encrypt via DNS challenge)
    │
    ├── authentik (SSO, forward-auth for all services)
    ├── immich (self-hosted Google Photos alternative)
    ├── home-assistant (smart home)
    ├── grafana / prometheus (observability)
    ├── headscale (self-hosted Tailscale coordination server)
    └── ... (20+ services)
```

## Storage

| Mount | Purpose |
|-------|---------|
| `/` (SSD) | OS, Docker images, app configs (~100 GB) |
| NAS (NFS4) | Photos, backups, long-term storage (~17 TB Synology) |

## DNS (internal)

dnsmasq routes `*.yourdomain.com` to the server IP for LAN access.
Tailscale/Headscale provides remote access without opening ports.
