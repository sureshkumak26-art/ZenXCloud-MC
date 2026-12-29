#!/usr/bin/env bash
set -Eeuo pipefail

# Bootstrap prerequisites only. This does NOT enroll a node or install an agent binary.
# The release URL and signed checksum must be published before enabling unattended install.
if [[ $EUID -ne 0 ]]; then echo "Run with sudo: sudo bash install.sh"; exit 1; fi
if [[ ! -r /etc/os-release ]]; then echo "Cannot identify Linux distribution."; exit 1; fi
. /etc/os-release
if [[ "${ID:-}" != "ubuntu" || ( "${VERSION_ID:-}" != "22.04" && "${VERSION_ID:-}" != "24.04" ) ]]; then
  echo "Supported systems: Ubuntu 22.04 LTS and Ubuntu 24.04 LTS."; exit 1
fi
UBUNTU_CODENAME="${VERSION_CODENAME:-${UBUNTU_CODENAME:-}}"
if [[ -z "$UBUNTU_CODENAME" ]]; then echo "Could not detect Ubuntu codename."; exit 1; fi
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y ca-certificates curl gnupg
if ! command -v docker >/dev/null 2>&1; then
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
  chmod a+r /etc/apt/keyrings/docker.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${UBUNTU_CODENAME} stable" > /etc/apt/sources.list.d/docker.list
  apt-get update
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
systemctl enable --now docker
echo
echo "Docker Engine is ready."
echo "Agent installation and panel enrollment are intentionally not enabled yet."
echo "Do not expose the Docker socket or agent port to the public internet."
