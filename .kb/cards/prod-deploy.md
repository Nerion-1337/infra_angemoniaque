---
title: Production Hostinger : HTTPS, déploiement continu, sauvegarde avant migration
slug: prod-deploy
status: done
updated: 2026-12-24
files:
  - docker-compose.prod.yml
  - nginx/nginx.conf
  - scripts/init-tls.sh
  - scripts/backup-db.sh
  - update.sh
  - .github/workflows/cd.yml
  - .github/workflows/ci.yml
symbols:
  - 
tests:
  - .github/workflows/ci.yml
---
## Purpose
Mise en production sur un VPS (Hostinger) : HTTPS Let's Encrypt, en-têtes de sécurité, déploiement automatique à chaque push sur main, sauvegarde de la base avant chaque migration. Procédure détaillée : MISE_EN_PRODUCTION.md (local, ignoré par Git).

## Business rules
- nginx/nginx.conf est un GABARIT (image nginx : /etc/nginx/templates, ${DOMAIN} remplacé au démarrage, variables nginx intactes) ; HTTPS seulement (80 → 301, sauf /.well-known/acme-challenge), nom d'hôte inconnu refusé (ssl_reject_handshake), HSTS 1 an sans preload, CSP connect-src 'self' wss://DOMAIN, X-Forwarded-Host = $host (jamais l'en-tête brut).
- Limitation de débit Nginx par IP (api 20 r/s, auth 2 r/s, 50 connexions) en plus de celle du back ; /api/agent/ renvoie toujours 404 (l'agent appelle le back sur 127.0.0.1:3000).
- Prod : restart unless-stopped et journaux plafonnés (5 × 20 Mo) partout ; postgres, migrator et pgadmin ne reçoivent que leurs variables (pas tout le fichier d'environnement) ; back publié sur 127.0.0.1:3000 seulement ; PUBLIC_URL = https://DOMAIN.
- Certificat : scripts/init-tls.sh (certbot --standalone, nom de certificat fixe « angemoniaque ») une fois, puis service certbot (renew --webroot toutes les 12 h) et Nginx relu toutes les 6 h.
- update.sh prod : verrou flock (déploiements simultanés de 3 dépôts), sauvegarde scripts/backup-db.sh prod AVANT le migrator, reconstruction, docker image prune.
- backup-db.sh : docker compose exec -T (pas -t : CRLF), gzip dans backups/, 14 derniers gardés ; backups/ et certbot/ ignorés par Git.
- CD : cd.yml (workflow_run de infra-ci réussi sur main, ou à la main) et job deploy des CI back/front → ssh-action figée + empreinte d'hôte (SSH_FINGERPRINT) → ./update.sh prod ; environnement GitHub « production ».

- update.sh prod télécharge aussi la base de localisation des IP (scripts/geoip.sh, avant les migrations) ; le back la lit en lecture seule depuis ./geo.

## Pitfalls
- La CI teste nginx -t avec un certificat jetable (le gabarit exige un certificat présent).
- Les fichiers .github ne passent pas par le relais de la plateforme : l'humain les pousse.
- docker-compose.yml (base, historique) monte encore nginx.conf : ne plus l'utiliser pour lancer la prod.
