---
title: Scripts d'installation locale et de mise à jour (dev / prod)
slug: install-update-scripts
status: done
updated: 2026-12-02
files:
  - install.sh
  - update.sh
  - Makefile
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Une commande pour installer le projet en local, une pour tout mettre à jour après une modification du front, du back ou de la base.

## Business rules
- `install.sh [dev|prod]` : vérifie Docker / Compose ; clone backend et frontend s'ils manquent (URL déduite du remote d'infra, `infra_` → `backend_` / `frontend_`, même branche) ; `.env` créé depuis `.env.example` seulement s'il manque, JWT_SECRET aléatoire ; `up -d --build` ; migrator ; attend la réponse HTTP (8080 dev, 80 prod).
- `update.sh [dev|prod] [--no-pull]` : `git pull --ff-only` (infra d'abord ; si infra change, le script se relance) ; migrator (`run --rm`) ; DEV : `npm install` dans le conteneur si package.json / package-lock.json ont changé (node_modules en volumes), puis restart ; PROD : `up -d --build backend frontend nginx`.
- Jamais de `down -v` ni d'écrasement de `.env` : relançables sans risque.

## Gotchas
- LF obligatoire (`.gitattributes *.sh eol=lf`) ; Windows : Git Bash ou WSL.
- `pull` échoue (sortie 1) si le dépôt a des modifications locales ou a divergé : à régler à la main.

## Tests
Essai à blanc avec un faux `docker` et des dépôts git locaux (clonage, .env, npm install seulement pour le dépôt modifié, chemin prod).
