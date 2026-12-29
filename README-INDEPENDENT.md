# ZenXCloud MC Node Enrollment (early foundation)

This independent panel uses Next.js, NestJS, PostgreSQL, Docker and a Go node agent. It does not use Pterodactyl or Wings.

## Central panel/API

1. Copy `.env.example` to `.env`.
2. Set strong random values for `POSTGRES_PASSWORD` and `ADMIN_API_KEY`. Keep `.env` private.
3. Set `DATABASE_URL` to use the same PostgreSQL username/password/database.
4. Start the API/database: `docker compose up -d --build`.

The API listens on 127.0.0.1:4000 on the host. Put it behind an HTTPS reverse proxy before enrolling remote nodes.

Create a short-lived (15 minute), single-use enrollment token from the central host:

```bash
curl -fsS -X POST http://127.0.0.1:4000/api/nodes/enrollment-tokens \
  -H "x-admin-api-key: $ADMIN_API_KEY" -H "content-type: application/json" \
  -d '{"nodeName":"node-01"}'
```

Set `ADMIN_API_KEY` in your shell from the private .env file first; do not paste it into public chats or commit it.

## Install a node agent

On the target Ubuntu 22.04/24.04 VPS, clone the repository and run the Docker prerequisite installer first. Then run:

```bash
sudo bash deploy/node/install-agent.sh
```

Enter the central panel HTTPS URL, the one-time token, and this node's public address. The agent enrolls once, stores its long-lived credential in `/etc/zenxcloud/agent-token` (mode 0600), then sends authenticated heartbeats every 30 seconds.

Check it with:

```bash
sudo systemctl status zenxcloud-agent --no-pager
sudo journalctl -u zenxcloud-agent -n 50 --no-pager
```

List enrolled nodes: `GET /api/nodes`.

## Current scope and security limits

Implemented: admin-key-protected token issuance, hashed single-use enrollment tokens, hashed per-node credentials, HTTPS-only outbound agent connection, heartbeat and basic host CPU-thread/RAM/disk-capacity reporting.

Not implemented: admin/customer login UI, node removal/rotation UI, TLS certificate automation, Docker server provisioning, console, file manager, SFTP, backups, billing, reseller API, migrations or production security audit. The Go agent does not expose a public control port and does not mount/access the Docker socket. Do not expose PostgreSQL publicly. Restrict the API behind HTTPS and protect the admin key.
