#!/usr/bin/env bash
set -u
ok(){ printf " [OK] %s\n" "$*"; }
warn(){ printf " [WARN] %s\n" "$*"; }
bad(){ printf " [FAIL] %s\n" "$*"; }
printf "ZenXCloud MC preflight\n======================\n"
if [[ $EUID -eq 0 ]]; then ok "Running as root"; else warn "Not root (installation requires root)"; fi
if [[ -r /etc/os-release ]]; then . /etc/os-release; printf " OS: %s\n" "${PRETTY_NAME:-unknown}"; [[ "${ID:-}" == ubuntu && ( "${VERSION_ID:-}" == 22.04 || "${VERSION_ID:-}" == 24.04 ) ]] && ok "Supported Ubuntu release" || warn "Installer wrapper supports Ubuntu 22.04/24.04 only"; else bad "Cannot read /etc/os-release"; fi
for bin in curl systemctl; do command -v "$bin" >/dev/null 2>&1 && ok "$bin available" || warn "$bin missing"; done
if command -v systemd-detect-virt >/dev/null 2>&1; then virt="$(systemd-detect-virt || true)"; printf " Virtualization: %s\n" "${virt:-unknown}"; case "$virt" in lxc|openvz|vz) warn "Container virtualization may not support Docker/Wings; verify nested Docker support" ;; *) ok "No known LXC/OpenVZ blocker detected" ;; esac; fi
for port in 80 443; do if command -v ss >/dev/null 2>&1 && ss -ltn "( sport = :$port )" | grep -q LISTEN; then warn "Port $port already has a listener"; else ok "No listener detected on port $port"; fi; done
printf "\nDNS must point the panel/node hostname to this server before requesting TLS. Open TCP 80/443 for panel TLS; open only the game allocations you intend to use.\n"
