# ZenXCloud MC

**Power Beyond Hosting** — a branded Minecraft hosting platform built around the proven Pterodactyl Panel + Wings architecture.

> This repository contains ZenXCloud-owned branding, theme assets, deployment documentation and integration scaffolding. It does not redistribute the Pterodactyl source code. Install Pterodactyl from its upstream project and retain its license notices.

## Planned platform

- Pterodactyl Panel for accounts, servers, allocations, schedules, backups and permissions.
- Wings on each game node for Docker-based server lifecycle and resource isolation.
- Admin, customer and reseller workflows.
- Multiple nodes with node health and capacity visibility.
- Minecraft eggs/templates: Vanilla, Paper, Purpur, Spigot, Fabric, Forge, NeoForge, Velocity and BungeeCord.
- Live console, file manager, backups, schedules and database management through Pterodactyl.
- ZenXCloud visual identity, responsive UI and animated Discord community mark.
- Future billing integration: Cashfree (UPI) and supported crypto processor, configured with server-side credentials only.

## Repository layout

- `theme/zenxcloud.css` — brand tokens and UI theme styles.
- `theme/README.md` — integration notes and current limitations.
- `docs/ARCHITECTURE.md` — deployment topology and component responsibilities.
- `docs/INSTALL.md` — installation outline and security checklist.
- `.env.example` — names of optional integration settings (no secrets).

## Important

This is an integration/customization project, not a replacement for Pterodactyl Panel or Wings. The initial commit provides the project foundation and theme assets; it does not yet install a production panel, create admin credentials, provision nodes, or enable payment processing.

Never expose panel application keys, database passwords, Cashfree secrets, crypto API keys, or Wings tokens in frontend code or Git history.

## Upstream

- Pterodactyl Panel: https://github.com/pterodactyl/panel
- Pterodactyl Wings: https://github.com/pterodactyl/wings
- Pterodactyl documentation: https://pterodactyl.io/

## Brand

- Name: **ZenXCloud MC**
- Tagline: **Power Beyond Hosting**
- Community mark (animated GIF): https://cdn.discordapp.com/icons/1547198576684306532/a_c315380fba0ecd6086d1b3f4a29871e5.gif?size=4096
