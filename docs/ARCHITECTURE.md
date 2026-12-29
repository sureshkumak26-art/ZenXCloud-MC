# ZenXCloud MC architecture

## Control plane

One panel VPS runs the Pterodactyl Panel web application, queue worker, scheduler, MariaDB and Redis. Place it behind HTTPS using a reverse proxy. Do not expose database or Redis ports publicly.

## Game plane

Each game node runs Wings and Docker. Wings connects securely to the Panel API. Nodes should have unique names, public FQDNs, valid TLS, and explicitly configured allocation ranges. Keep Wings credentials private.

## Request flow

1. Customer registers and signs in to the Panel.
2. Admin creates locations, nodes, nests/eggs and allocations.
3. A server is created for a customer and assigned to a node/allocation.
4. Panel queues lifecycle work; Wings performs container operations.
5. Customer uses the Panel console, files, backups and schedules.

## Roles

- Admin: platform-wide configuration, users, nodes, allocations and server management.
- Customer: access only to assigned servers and permitted resources.
- Reseller: a separately implemented entitlement/billing layer that must enforce quotas and ownership server-side. Do not treat a hidden frontend menu as authorization.

## Integrations

Cashfree and crypto payments require a backend service, verified webhook signatures, idempotent payment records and a provisioning queue. Never put provider secrets in browser JavaScript. Payment success must be verified server-to-server before creating or upgrading a server.

## Reliability and security

- Pin Panel and Wings versions; back up database and server data.
- Use least-privilege Linux accounts and firewall rules.
- Use unique node credentials and rotate them after suspected exposure.
- Restrict SFTP and allocation ranges; monitor disk, memory and CPU.
- Test upgrades on staging before production.
