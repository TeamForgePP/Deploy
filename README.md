# Deploy (TeamForge)

Infra/deploy repository for production:
- Nginx serves frontend static at `team-forge.ru`
- Nginx proxies backend at `api.team-forge.ru` -> `http://127.0.0.1:8000`
- HTTPS via Let's Encrypt (certbot)

## Requirements (server)
- Ubuntu/Debian VM
- Backend container is already running on `127.0.0.1:8000`
- DNS A records:
  - team-forge.ru -> SERVER_IP
  - www.team-forge.ru -> SERVER_IP
  - api.team-forge.ru -> SERVER_IP
- Ports open: 80, 443

## Setup
```bash
cd Deploy/prod
sudo bash scripts/00_bootstrap.sh
cp env/prod.env.example env/prod.env
# edit env/prod.env (email, paths if needed)
sudo bash scripts/10_install_nginx.sh
sudo bash scripts/20_enable_https.sh
