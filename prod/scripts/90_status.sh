#!/usr/bin/env bash
set -euo pipefail

echo "== nginx =="
sudo systemctl status nginx --no-pager -l || true
echo

echo "== nginx test =="
sudo nginx -t || true
echo

echo "== listeners =="
sudo ss -lntp | egrep ':80|:443|:8000' || true
echo

echo "== http checks =="
curl -I http://127.0.0.1:8000/ | head || true
echo
