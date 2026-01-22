#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo bash $0"
  exit 1
fi

apt update
apt install -y nginx certbot python3-certbot-nginx curl git

# Firewall (если ufw используется)
if command -v ufw >/dev/null 2>&1; then
  ufw allow 80/tcp || true
  ufw allow 443/tcp || true
fi

echo "Bootstrap complete."
echo "Next: copy prod/env/prod.env.example -> prod/env/prod.env and run 10_install_nginx.sh"
