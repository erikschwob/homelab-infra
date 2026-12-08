# Security Hardening

## CrowdSec (Intrusion Prevention)

CrowdSec is an open-source, collaborative IPS that uses crowd-sourced threat intelligence.

**Setup:**
```bash
# After container start, register your bouncer key
docker exec crowdsec cscli bouncers add traefik-bouncer
# Copy the output key → CROWDSEC_LAPI_KEY in traefik-dynamic.yaml
```

**Useful commands:**
```bash
docker exec crowdsec cscli decisions list          # Active blocks
docker exec crowdsec cscli alerts list             # Recent alerts
docker exec crowdsec cscli hub update && cscli hub upgrade  # Update parsers
```

## Authentik (SSO)

Authentik provides OpenID Connect / SAML SSO for all services.
Configure outposts per service in the Authentik admin UI.

**Default port:** 6080 (HTTP), 6443 (HTTPS)

## Firewall (ufw)

Recommended minimal ruleset:
```bash
ufw default deny incoming
ufw allow 22/tcp      # SSH (restrict to known IPs if possible)
ufw allow 80/tcp      # HTTP → redirected to HTTPS by Traefik
ufw allow 443/tcp     # HTTPS
ufw allow 1883/tcp    # MQTT (local only)
ufw enable
```

## Fail2ban

Fail2ban is a lightweight alternative to CrowdSec for SSH brute-force protection.
If running both, configure fail2ban to protect SSH only and CrowdSec for HTTP.
