# Installation plan

This repository currently contains the ZenXCloud brand layer and architecture scaffold. It is not yet a one-command installer.

## Supported target

Ubuntu 22.04 LTS or 24.04 LTS on a clean VPS. Use a separate VPS for game nodes where possible.

## Required deployment inputs

- Panel FQDN (for example, panel.example.com)
- A valid email address for TLS certificates
- Database credentials generated on the server
- A private application key generated during Panel setup
- One or more node FQDNs and allocation ranges
- Firewall access for HTTPS and the game ports you actually allocate

## Safe deployment sequence

1. Point the panel DNS record to the panel VPS.
2. Install the selected, pinned Pterodactyl Panel release using the upstream documentation.
3. Configure MariaDB, Redis, queue worker, scheduler and HTTPS.
4. Install Docker and the matching Wings release on each node.
5. Create locations, nodes and allocations in the Panel; install the generated Wings configuration securely.
6. Import and test the Minecraft eggs you intend to offer.
7. Integrate the ZenXCloud theme against that exact Panel version.
8. Add billing only after webhook verification, idempotency and provisioning tests pass.

Upstream guide: https://pterodactyl.io/panel/1.0/getting_started.html

Do not run an unreviewed remote shell installer as root. This project will add a reviewed, version-pinned installer after the target Panel release and deployment topology are fixed.
