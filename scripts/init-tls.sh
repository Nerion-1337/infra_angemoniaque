#!/usr/bin/env bash
# Premier certificat HTTPS (Let's Encrypt), une seule fois, AVANT le premier `./update.sh prod`.
# Le port 80 doit être libre (Nginx arrêté) et le DNS de DOMAIN et www.DOMAIN pointer sur ce serveur. Les renouvellements sont ensuite
# faits par le service `certbot` (docker-compose.prod.yml), par le dossier certbot/www servi par Nginx.
set -euo pipefail
cd "$(dirname "$0")/.."
DOMAIN="$(grep -E '^DOMAIN=' .env | cut -d= -f2-)"; MAIL="$(grep -E '^LETSENCRYPT_EMAIL=' .env | cut -d= -f2-)"
[ -n "$DOMAIN" ] && [ -n "$MAIL" ] || { echo "Renseignez DOMAIN et LETSENCRYPT_EMAIL dans .env"; exit 1; }
mkdir -p certbot/conf certbot/www
docker compose -f docker-compose.prod.yml stop nginx 2>/dev/null || true
docker run --rm -p 80:80 -v "$PWD/certbot/conf:/etc/letsencrypt" certbot/certbot:v3.0.1 certonly --standalone \
  --cert-name angemoniaque -d "$DOMAIN" -d "www.$DOMAIN" --email "$MAIL" --agree-tos --no-eff-email --non-interactive
echo "Certificat prêt pour $DOMAIN : lancez ./update.sh prod"
