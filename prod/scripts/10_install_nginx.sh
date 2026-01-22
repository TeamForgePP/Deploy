#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo bash $0"
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROD_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"

ENV_FILE="$PROD_DIR/env/prod.env"
if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing $ENV_FILE"
  echo "Create it from $PROD_DIR/env/prod.env.example"
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

mkdir -p "${TF_FRONT_ROOT}"

# snippets
install -d /etc/nginx/snippets
cp -f "$PROD_DIR/nginx/snippets/proxy_common.conf" /etc/nginx/snippets/teamforge_proxy_common.conf
cp -f "$PROD_DIR/nginx/snippets/security_headers.conf" /etc/nginx/snippets/teamforge_security_headers.conf

# sites (кладём под именами доменов)
cp -f "$PROD_DIR/nginx/sites-available/team-forge.ru.conf" "/etc/nginx/sites-available/${TF_DOMAIN}"
cp -f "$PROD_DIR/nginx/sites-available/api.team-forge.ru.conf" "/etc/nginx/sites-available/${TF_API_DOMAIN}"

# enable
ln -sf "/etc/nginx/sites-available/${TF_DOMAIN}" "/etc/nginx/sites-enabled/${TF_DOMAIN}"
ln -sf "/etc/nginx/sites-available/${TF_API_DOMAIN}" "/etc/nginx/sites-enabled/${TF_API_DOMAIN}"

# disable default
rm -f /etc/nginx/sites-enabled/default || true

nginx -t
systemctl reload nginx

echo "Nginx installed and reloaded."
echo "Check:"
echo "  curl -I http://${TF_API_DOMAIN}"
echo "  curl -I http://${TF_DOMAIN}"
