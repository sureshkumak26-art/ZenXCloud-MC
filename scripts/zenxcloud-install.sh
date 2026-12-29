#!/usr/bin/env bash
set -Eeuo pipefail

# ZenXCloud MC bootstrap wrapper for the community Pterodactyl installer.
# It deliberately asks for confirmation before executing any downloaded root script.

RED='\033[0;31m'; CYAN='\033[0;36m'; RESET='\033[0m'
say(){ printf "%b\n" "${CYAN}[ZenXCloud MC]%b $*" "$RESET"; }
die(){ printf "%b\n" "${RED}[ERROR]%b $*" "$RESET" >&2; exit 1; }

[[ "${EUID}" -eq 0 ]] || die "Run as root: sudo bash scripts/zenxcloud-install.sh"
[[ -r /etc/os-release ]] || die "Cannot identify operating system."
. /etc/os-release
[[ "${ID:-}" == ubuntu ]] || die "This bootstrap currently targets Ubuntu 22.04/24.04 only. Detected: ${PRETTY_NAME:-unknown}"
case "${VERSION_ID:-}" in 22.04|24.04) ;; *) die "Unsupported Ubuntu release: ${VERSION_ID:-unknown}" ;; esac
command -v curl >/dev/null 2>&1 || { apt-get update; apt-get install -y curl ca-certificates; }

say "ZenXCloud MC installs upstream Pterodactyl Panel/Wings; it does not replace their source."
say "This wrapper downloads the community-maintained installer from pterodactyl-installer.se."
say "That upstream script will run with root privileges and may install packages, change firewall/web-server settings and create services."
say "Review its source before continuing. Project: https://github.com/pterodactyl-installer/pterodactyl-installer"
printf "\nChoose what to install:\n  1) Panel only\n  2) Wings node only\n  3) Panel + Wings on this same machine\n  q) Quit\n"
read -r -p "Selection [1/2/3/q]: " choice
case "$choice" in 1|2|3) ;; q|Q) exit 0 ;; *) die "Invalid selection." ;; esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
installer="$tmp/install.sh"
curl -fL --proto '=https' --tlsv1.2 https://pterodactyl-installer.se -o "$installer"
chmod 700 "$installer"
say "Downloaded installer SHA256:"
sha256sum "$installer"
printf "\n"
read -r -p "Type INSTALL to execute this downloaded root installer: " confirm
[[ "$confirm" == INSTALL ]] || die "Cancelled. No installation was started."

# Upstream installer is interactive; let it ask for its own version, domain,
# database, admin account, TLS and firewall settings.
bash "$installer"

say "Upstream installer has exited."
say "Next: create a location, node and allocations in the Panel, then paste the generated Wings configuration on the node."
say "Theme files from this repository are not automatically injected into upstream Panel internals."
say "See docs/INSTALL.md and docs/THEME-INTEGRATION.md."
