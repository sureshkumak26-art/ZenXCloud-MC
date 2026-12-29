# ZenXCloud MC — Independent multi-node Minecraft panel

ZenXCloud MC is an independent Minecraft hosting control panel. It does **not** use Pterodactyl Panel or Wings.

## Architecture
- `apps/web`: Next.js customer dashboard prototype.
- `apps/api`: NestJS API foundation and Prisma data model.
- `apps/agent`: Go node-agent health-listener foundation.
- `deploy/node/install.sh`: Ubuntu 22.04 Docker prerequisite bootstrap.
- PostgreSQL 16 and private Docker Compose network.

## Current implementation status

### Implemented in this repository
- Dark neon customer dashboard, login and registration UI (demo only).
- NestJS API bootstrap with health endpoint and initial node routes.
- Prisma Node and one-time enrollment-token data models.
- Go agent health endpoint bound to localhost by default.
- Ubuntu 22.04 bootstrap script for Docker Engine.
- Compose foundation for private PostgreSQL and API services.

### Not implemented / not production-ready
- Real user authentication, admin RBAC, session security or customer registration.
- Node token issuance, hashed-token verification, enrollment, heartbeat persistence or node list persistence.
- Agent TLS/mTLS, signed release distribution, Docker provisioning, server lifecycle, console, SFTP, file manager, backups or migration.
- Payments, Cashfree, crypto billing, reseller API or production monitoring.
- No production build, integration test or security audit has been completed.

The API deliberately returns no real node records and rejects enrollment until secure token issuance and verification are implemented. The Go agent exposes only a local health endpoint; it cannot manage Docker containers or run shell commands. The installer only prepares Docker and does not enroll the node or install an agent binary.

## Local development

Requirements: Node.js 22+, npm 10+, Docker Engine and Docker Compose.

1. Copy `deploy/.env.example` to `.env` and replace the sample password with a long random secret. Set `DATABASE_URL` to use the same password.
2. Start infrastructure: `docker compose up -d postgres`.
3. Install dependencies from the repository root: `npm install`.
4. Generate Prisma client: `npm --workspace @zenxcloud/api run prisma:generate`.
5. Start API: `npm run dev:api`.
6. Start web UI in another terminal: `npm run dev`.

The API health endpoint is `http://127.0.0.1:4000/api/nodes/health`. The web UI still uses demo data and is not yet connected to the API.

## Node prerequisite bootstrap

On a dedicated Ubuntu 22.04 game-node VPS, after reviewing the script:

```bash
sudo bash deploy/node/install.sh
```

This installs Docker Engine only. Do not expose the Docker socket or agent port to the public internet. Do not use a guessed `curl | bash` URL: a signed agent release and verified installer URL must exist before offering unattended installation.

## Security requirements before production
- Hash one-time enrollment tokens at rest; make them short-lived and single-use.
- Use TLS with per-node identity (prefer mTLS) for all agent communication.
- Keep PostgreSQL, Redis and Docker socket private.
- Use least-privilege service accounts, strict firewall rules and resource limits.
- Never execute arbitrary shell commands supplied by panel users.
- Add audit logs, rate limits, backups, secret rotation and security tests.
