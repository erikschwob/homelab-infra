# Monitoring Stack

Grafana + Prometheus for homelab observability.

## Dashboards

Import these Grafana dashboard IDs from grafana.com:

| Dashboard | ID | Description |
|-----------|-----|-------------|
| Node Exporter Full | 1860 | CPU, RAM, disk, network per host |
| Docker Containers | 893 | Container resource usage |
| Traefik | 17346 | Request rate, latency, error rate |
| CrowdSec | 14072 | Blocked IPs, attack types |

## Alerting

Grafana alerting (built-in, free) handles notifications.
Recommended channels: Telegram bot or email.

Alertmanager is an alternative if Prometheus-native alerting is preferred.
