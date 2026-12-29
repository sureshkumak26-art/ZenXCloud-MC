# ZenXCloud MC — Independent panel build

This implementation is a standalone project. It does not use Pterodactyl Panel or Wings.

## Selected stack
- Next.js / React customer panel UI
- NestJS API (separate app)
- Go node agent (separate service)
- Docker Engine on Ubuntu 22.04 game nodes
- PostgreSQL + Redis
- Multi-node control-plane architecture

## Current panel milestone
The Next.js dashboard is a UI prototype with sample metrics and servers. Navigation and action buttons are interactive demonstrations. It is not yet connected to persistent user, billing, server, or node APIs. Do not use demo metrics as live operational data.

## Next milestones
1. API persistence, migrations and authentication (PostgreSQL).
2. Node enrollment with per-node credentials and mutual TLS.
3. Hardened agent command allowlist and Docker lifecycle implementation.
4. Container image/egg catalog and server provisioning queue.
5. Console WebSocket proxy, file transfer, backups and schedules.
6. Admin/customer/reseller RBAC, audited billing and verified payment webhooks.

## Security
Never expose node credentials or database secrets to the browser. Do not expose the Docker socket to public networks. Bind agent endpoints to a private management network or localhost behind authenticated mTLS. The initial agent must not execute arbitrary shell commands.
