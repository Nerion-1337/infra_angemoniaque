#!/usr/bin/env bash
# Mise à jour après une modification du front, du back ou de la base. Usage, depuis le dossier infra :
#   ./update.sh            → DEV  : récupère le code, joue les migrations, réinstalle les paquets npm si besoin, redémarre
#   ./update.sh prod       → PROD : idem, puis reconstruit les images du back et du front
#   ./update.sh dev --no-pull   → sans git pull (code déjà à jour ou modifié à la main)
# Sans risque à relancer : les migrations déjà jouées sont sautées (suivi game_schema.schema_migrations) ; rien n'est effacé.
set -euo pipefail
cd "$(dirname "$0")"
MODE=dev PULL=yes
for a in "$@"; do case "$a" in dev|prod) MODE=$a ;; --no-pull) PULL=no ;; *) echo "Usage : $0 [dev|prod] [--no-pull]"; exit 1 ;; esac; done
FILE="docker-compose.$MODE.yml"; DC=(docker compose -f "$FILE")
BACK="${BACKEND_PATH:-../backend}" FRONT="${FRONTEND_PATH:-../frontend}"
step() { printf '\n\033[1;33m==> %s\033[0m\n' "$*"; }
[ -f .env ] || { echo ".env manquant : lancez d'abord ./install.sh"; exit 1; }

if [ "$MODE" = prod ]; then
  # Un seul déploiement à la fois, git pull compris (push simultanés sur infra, back et front : trois déploiements continus) ; les suivants attendent.
  exec 9>/tmp/angemoniaque-update.lock; flock 9
fi

# Récupère un dépôt ; affiche « oui » si package.json / package-lock.json ont changé.
pull() {
  local dir=$1 before="${2:-$(git -C "$1" rev-parse HEAD)}"   # 2e argument : commit de départ (avant un changement de branche)
  if ! git -C "$dir" pull --ff-only >&2; then echo "$dir : pull impossible (modifications locales ou branches divergées) — à régler à la main." >&2; exit 1; fi
  git -C "$dir" diff --quiet "$before" HEAD -- package.json package-lock.json && echo non || echo oui
}
# Les trois dépôts doivent être sur la MÊME branche qu'infra (sinon un vieux back tourne sur une base à jour).
align() {
  local dir=$1 cur; cur="$(git -C "$dir" rev-parse --abbrev-ref HEAD)"; [ "$cur" = "$BRANCH" ] && return 0
  echo "$dir est sur « $cur », infra sur « $BRANCH » : bascule sur « $BRANCH »." >&2
  git -C "$dir" diff --quiet && git -C "$dir" diff --cached --quiet || { echo "$dir a des modifications locales : committez-les ou mettez-les de côté (git stash), puis relancez." >&2; exit 1; }
  git -C "$dir" fetch origin >&2 && git -C "$dir" switch "$BRANCH" >&2
}
NPM_BACK=non NPM_FRONT=non
if [ "$PULL" = yes ]; then
  step "Récupération du code (git pull)"
  if [ -z "${INFRA_PULLED:-}" ]; then   # infra d'abord : si ce script change, on relance la nouvelle version
    before="$(git rev-parse HEAD)"; pull . >/dev/null
    [ "$before" = "$(git rev-parse HEAD)" ] || { echo "infra mis à jour : relance du script"; INFRA_PULLED=1 exec "$0" "$@"; }
  fi
  BRANCH="$(git rev-parse --abbrev-ref HEAD)"; b0="$(git -C "$BACK" rev-parse HEAD)"; f0="$(git -C "$FRONT" rev-parse HEAD)"
  align "$BACK"; align "$FRONT"
  NPM_BACK="$(pull "$BACK" "$b0")"; NPM_FRONT="$(pull "$FRONT" "$f0")"
fi

step "Localisation des IP (base DB-IP, mensuelle)"
./scripts/geoip.sh
step "Base de données : migrations manquantes"
"${DC[@]}" up -d postgres redis
# Production : sauvegarde AVANT de migrer (une migration ratée se répare à partir de ce fichier, backups/).
if [ "$MODE" = prod ]; then ./scripts/backup-db.sh prod; fi
"${DC[@]}" run --rm migrator

if [ "$MODE" = dev ]; then
  # Les node_modules vivent dans des volumes : à réinstaller quand les dépendances changent.
  if [ "$NPM_BACK" = oui ];  then step "Nouvelles dépendances du back";  "${DC[@]}" run --rm --no-deps backend npm install;  fi
  if [ "$NPM_FRONT" = oui ]; then step "Nouvelles dépendances du front"; "${DC[@]}" run --rm --no-deps frontend npm install; fi
  step "Redémarrage du back et du front"
  "${DC[@]}" up -d
  "${DC[@]}" restart backend frontend nginx   # nginx : relit sa configuration (montée en lecture seule)
else
  step "Reconstruction des images et redémarrage"
  "${DC[@]}" up -d --build backend frontend nginx certbot
  "${DC[@]}" restart nginx   # relit sa configuration (montée en lecture seule)
  docker image prune -f >/dev/null   # anciennes images sans étiquette (sinon le disque du VPS se remplit à chaque déploiement)
fi

step "Dernières migrations jouées"
"${DC[@]}" exec -T postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB" -c "SELECT name, applied_at FROM game_schema.schema_migrations ORDER BY name DESC LIMIT 5"'
"${DC[@]}" ps
printf '\n\033[1;32mMise à jour terminée (%s).\033[0m\n' "$MODE"
