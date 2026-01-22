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
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

# Проверка DNS (не стопаем скрипт, но выводим)
echo "DNS check:"
dig +short "$TF_DOMAIN" A || true
dig +short "$TF_API_DOMAIN" A || true

certbot --nginx \
  --non-interactive \
  --agree-tos \
  -m "$TF_LE_EMAIL" \
  -d "$TF_DOMAIN" \
  -d "$TF_WWW_DOMAIN" \
  -d "$TF_API_DOMAIN"

certbot renew --dry-run

echo "HTTPS enabled. Check:"
echo "  curl -I https://${TF_API_DOMAIN}/docs | head"
echo "  curl -I https://${TF_DOMAIN} | head"
