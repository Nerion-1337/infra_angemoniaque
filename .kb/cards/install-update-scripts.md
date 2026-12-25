---
title: Scripts d'installation locale et de mise à jour (dev / prod)
slug: install-update-scripts
status: done
updated: 2026-12-24
files:
  - install.sh
  - update.sh
  - install.ps1
  - update.ps1
  - Makefile
  - scripts/migrate.sh
  - scripts/geoip.sh
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Une commande pour installer le projet en local, une pour tout mettre à jour après une modification du front, du back ou de la base.

## Business rules
- (2026-12-16) update.sh prod : verrou (un déploiement à la fois), sauvegarde de la base avant les migrations, certbot démarré, anciennes images supprimées (card prod-deploy).
- `install.sh [dev|prod]` : vérifie Docker / Compose ; clone backend et frontend s'ils manquent (URL déduite du remote d'infra, `infra_` → `backend_` / `frontend_`, même branche) ; `.env` créé depuis `.env.example` seulement s'il manque, JWT_SECRET aléatoire ; `up -d --build` ; migrator ; attend la réponse HTTP (8080 dev, 80 prod).
- `update.sh [dev|prod] [--no-pull]` : `git pull --ff-only` (infra d'abord ; si infra change, le script se relance) ; migrator (`run --rm`) ; DEV : `npm install` dans le conteneur si package.json / package-lock.json ont changé (node_modules en volumes), puis restart ; PROD : `up -d --build backend frontend nginx`.
- Jamais de `down -v` ni d'écrasement de `.env` : relançables sans risque.

- (2026-12-24) update.sh / update.ps1, étape « Localisation des IP » avant les migrations : télécharge la base DB-IP City Lite (CC BY 4.0, mois courant sinon précédent) dans `geo/dbip-city-lite.mmdb` si elle manque ou date de plus de 35 jours (scripts/geoip.sh ; équivalent PowerShell). Un échec n'arrête jamais la mise à jour : la localisation reste « inconnue ». `geo/` est ignoré par Git (~125 Mo).

## Gotchas
- Premier administrateur : install ne demande plus ADMIN_EMAIL ; à la fin il rappelle la commande (`make <mode>-admin EMAIL=…`, ou `docker compose … exec backend …makeAdmin…` sous Windows) à lancer après l'inscription dans le jeu (audit, faille 4).
- backend / frontend doivent être sur la MÊME branche qu'infra : install et update basculent (`git switch`, refus si modifications locales) et réinstallent les dépendances si package.json diffère. Vu le 2026-12-02 : back resté sur main (table character_mounts supprimée par la 43) sur une base à jour → 500 à la création de personnage.
- Chemins PowerShell en `../backend` (accepté par Windows, et testable sous Linux).
- UN SEUL migrateur à la fois : `up -d` démarre aussi le service migrator ; installer = `build`, `up -d postgres redis`, `run --rm migrator`, PUIS `up -d` (sinon deux migrateurs rejouent le même fichier : doublon dans schema_migrations, vu le 2026-12-02). `migrate.sh` enregistre avec ON CONFLICT DO NOTHING en filet.
- Windows : PowerShell ne lance pas un `.sh` → `install.ps1` / `update.ps1`, mêmes étapes. Enregistrés en UTF-8 avec BOM + CRLF (sinon Windows PowerShell 5.1 lit les accents de travers) ; `.env` écrit en UTF-8 SANS BOM (lu par Docker).
- `.ps1` : `$ErrorActionPreference='Continue'` (en 5.1, 'Stop' fait échouer un programme qui écrit sur stderr) ; échecs testés via `$LASTEXITCODE` puis `throw`. Pas de guillemets doubles dans les arguments passés à docker (5.1 les retire).
- LF obligatoire pour `.sh` (`.gitattributes`), CRLF pour `.ps1`.
- `pull` échoue (sortie 1) si le dépôt a des modifications locales ou a divergé : à régler à la main.

## Tests
Essai à blanc (`.sh` en bash, `.ps1` en pwsh 7 : analyse syntaxique + déroulé dev/prod) avec un faux `docker` et des dépôts git locaux (clonage, .env, npm install seulement pour le dépôt modifié, chemin prod).
