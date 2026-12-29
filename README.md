# ZenXCloud MC

**Power Beyond Hosting** — an independent Minecraft hosting control panel.

> This project does not use Pterodactyl Panel or Wings. It is being built as a ZenXCloud-owned platform with a Next.js web panel, NestJS API, Go node agent and Docker-based game nodes.

## Selected architecture

- **Web panel:** Next.js + React
- **API:** NestJS + TypeScript
- **Node agent:** Go
- **Game isolation:** Docker Engine on Ubuntu 22.04 LTS
- **Data:** PostgreSQL + Redis
- **Deployment:** Multi-node; central control plane plus separately enrolled game nodes

## Current implementation

- `apps/web/app/page.tsx` — responsive dark-neon customer dashboard UI.
- `apps/web/app/style.css` — ZenXCloud dashboard styling and mobile layout.
- `apps/web/app/layout.tsx` — Next.js application layout.
- `README-INDEPENDENT.md` — independent architecture and milestones.

The dashboard currently uses sample/demo data. Buttons and navigation are UI demonstrations; they do not yet create real servers, authenticate accounts, connect to game nodes, or process payments. Do not treat sample metrics as live infrastructure status.

## Build status

This is the first panel UI milestone, not a production-ready hosting service. The next milestones are API persistence and authentication, secure node enrollment, container provisioning, live console, file management, backups, billing and reseller controls.

## Security requirements

- Keep database passwords, JWT secrets, node credentials and payment secrets on the server only.
- Never expose the Docker socket publicly.
- Node communication must use authenticated private networking and preferably mutual TLS.
- The node agent must use a strict operation allowlist; never accept arbitrary shell commands from customers.
- Verify payment webhooks and make provisioning idempotent before enabling paid server creation.

## Brand

- Name: **ZenXCloud MC**
- Tagline: **Power Beyond Hosting**
- Community mark: https://cdn.discordapp.com/icons/1547198576684306532/a_c315380fba0ecd6086d1b3f4a29871e5.gif?size=4096
