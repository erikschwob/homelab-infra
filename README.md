# homelab-infra

Infrastructure-as-Code for a self-hosted home server running 30+ Docker services.
Built on Ubuntu Server with Traefik, Authentik SSO, CrowdSec IPS, and a Synology NAS
as primary storage backend.

> **AI Engineering note:** This project was developed and maintained with
> [Claude Code](https://claude.ai/code) as an AI pair-programming assistant.
> Architecture decisions and operational knowledge are the author's own;
> Claude assisted with configuration generation, debugging, and documentation.

## Architecture

```mermaid
graph TD
    Internet --> CF[Cloudflare DNS\nyourdomain.com]
    CF --> Router[Home Router\nPort-forward 80+443]
    Router --> Traefik[Traefik v3\nReverse Proxy + TLS]

    Traefik --> Authentik[Authentik\nSSO / Forward Auth]
    Traefik --> Immich[Immich\nPhoto Management]
    Traefik --> HA[Home Assistant\nSmart Home]
    Traefik --> Headscale[Headscale\nSelf-hosted Tailscale]
    Traefik --> Grafana[Grafana\nObservability]

    Traefik --> CrowdSec[CrowdSec\nIPS]
    CrowdSec --> Traefik

    subgraph Storage
        SSD[(SSD /\n~100 GB)]
        NAS[(NAS NFS\nSynology ~17 TB)]
    end
```

## Service overview

| Category | Services |
|----------|---------|
| **Reverse proxy / SSL** | Traefik v3 + Let's Encrypt (DNS challenge via Cloudflare) |
| **SSO** | Authentik (OIDC/SAML for all services) |
| **Security** | CrowdSec IPS + Traefik bouncer plugin |
| **Photos** | Immich (self-hosted Google Photos alternative) |
| **Smart Home** | Home Assistant + IKEA Dirigera Hub |
| **Database** | PostgreSQL 16, Valkey (Redis-compatible) |
| **Observability** | Grafana + Prometheus |
| **Remote access** | Headscale (self-hosted Tailscale coordination server) |

## Repository structure

```
homelab-infra/
├── traefik/            Traefik static + dynamic + internal routes config
├── monitoring/         Prometheus scrape config + Grafana dashboard IDs
├── security/           CrowdSec acquisition config + hardening notes
├── scripts/            health-check.sh and maintenance helpers
├── docs/               Architecture overview
├── docker-compose.example.yml   Annotated minimal example (sanitized)
└── .env.example        All required environment variables with descriptions
```

## Quick start

```bash
# 1. Clone and configure
git clone <this-repo>
cd homelab-infra
cp .env.example .env
# Edit .env with your domain and credentials

# 2. Start CrowdSec and generate the bouncer key
docker compose -f docker-compose.example.yml up -d crowdsec
docker exec crowdsec cscli bouncers add traefik-bouncer
# Copy key → CROWDSEC_LAPI_KEY in .env

# 3. Start the remaining services
docker compose -f docker-compose.example.yml up -d

# 4. Health check
bash scripts/health-check.sh
```

## Recommended Grafana dashboards

Import by ID from grafana.com:
- **1860** — Node Exporter Full (system metrics)
- **17346** — Traefik (request rate, errors, latency)
- **14072** — CrowdSec (blocked IPs, attack types)

## After reboot checklist

1. `sudo mount -a` — remount NFS
2. `bash scripts/health-check.sh` — verify all services
3. `cd ~/kobo-dashboard && docker compose up -d` — E-Ink dashboard (no restart policy)
