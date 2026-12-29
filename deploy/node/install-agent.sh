#!/usr/bin/env bash
set -Eeuo pipefail
if [[ $EUID -ne 0 ]]; then echo "Run as root: sudo bash deploy/node/install-agent.sh"; exit 1; fi
if [[ ! -f apps/agent/go.mod || ! -f apps/agent/main.go ]]; then echo "Run this script from the ZenXCloud-MC repository root."; exit 1; fi
. /etc/os-release
if [[ "${ID:-}" != ubuntu || ( "${VERSION_ID:-}" != "22.04" && "${VERSION_ID:-}" != "24.04" ) ]]; then echo "Ubuntu 22.04/24.04 required."; exit 1; fi
command -v docker >/dev/null 2>&1 || { echo "Docker is missing. Run deploy/node/install.sh first."; exit 1; }
read -r -p "Central panel HTTPS URL (e.g. https://panel.example.com): " PANEL_URL
read -r -p "One-time node enrollment token: " NODE_ENROLLMENT_TOKEN
read -r -p "Node public IPv4/hostname: " NODE_PUBLIC_ADDRESS
read -r -p "Node name/FQDN [$(hostname -f 2>/dev/null || hostname)]: " NODE_FQDN
NODE_FQDN="${NODE_FQDN:-$(hostname -f 2>/dev/null || hostname)}"
if [[ "$PANEL_URL" != https://* || -z "$NODE_ENROLLMENT_TOKEN" || -z "$NODE_PUBLIC_ADDRESS" ]]; then echo "HTTPS panel URL, enrollment token and public address are required."; exit 1; fi
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y golang-go
install -d -m 0700 /etc/zenxcloud
(
  cd apps/agent
  go build -trimpath -ldflags="-s -w" -o /usr/local/bin/zenxcloud-agent .
)
cat > /etc/zenxcloud/agent.env <<EOF
PANEL_URL=$PANEL_URL
NODE_ENROLLMENT_TOKEN=$NODE_ENROLLMENT_TOKEN
NODE_PUBLIC_ADDRESS=$NODE_PUBLIC_ADDRESS
NODE_FQDN=$NODE_FQDN
EOF
chmod 0600 /etc/zenxcloud/agent.env
cat > /etc/systemd/system/zenxcloud-agent.service <<'EOF'
[Unit]
Description=ZenXCloud MC Node Agent
After=network-online.target docker.service
Wants=network-online.target
Requires=docker.service

[Service]
Type=simple
User=root
EnvironmentFile=/etc/zenxcloud/agent.env
ExecStart=/usr/local/bin/zenxcloud-agent
Restart=always
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
ProtectHome=true
ProtectSystem=strict
ReadWritePaths=/etc/zenxcloud

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now zenxcloud-agent
echo
echo "ZenXCloud agent service installed."
echo "Check enrollment/heartbeat: journalctl -u zenxcloud-agent -f"
echo "This agent currently enrolls and reports node metrics; Docker provisioning is not implemented yet."
