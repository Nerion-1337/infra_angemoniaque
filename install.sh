#!/usr/bin/env bash
# Installation locale d'Angemoniaque (première fois). Usage, depuis le dossier infra :
#   ./install.sh          → DEV  (http://localhost:8080, code monté, rechargement à chaud)
#   ./install.sh prod     → PROD (http://localhost, images construites)
# Ce que fait le script :
#   1. vérifie Docker et Docker Compose ;
#   2. clone backend et frontend à côté d'infra s'ils manquent (mêmes compte GitHub et branche qu'infra) ;
#   3. crée .env depuis .env.example s'il manque, avec un JWT_SECRET aléatoire ;
#   4. construit et démarre les conteneurs (la base est créée et toutes les migrations jouées) ;
#   5. attend que le jeu réponde.
# Sans risque à relancer : rien n'est effacé (ni .env, ni la base).
set -euo pipefail
cd "$(dirname "$0")"
MODE="${1:-dev}"
case "$MODE" in
  dev)  FILE=docker-compose.dev.yml;  URL=http://localhost:8080 ;;
  prod) FILE=docker-compose.prod.yml; URL=http://localhost ;;
  *) echo "Usage : $0 [dev|prod]"; exit 1 ;;
esac
DC=(docker compose -f "$FILE")
step() { printf '\n\033[1;33m==> %s\033[0m\n' "$*"; }

step "Vérification de Docker"
command -v docker >/dev/null || { echo "Docker n'est pas installé : https://docs.docker.com/get-docker/"; exit 1; }
docker compose version >/dev/null 2>&1 || { echo "Docker Compose (v2, « docker compose ») est requis."; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker ne répond pas : démarrez Docker Desktop / le service docker."; exit 1; }

step "Dépôts backend et frontend"
BACK="${BACKEND_PATH:-../backend}" FRONT="${FRONTEND_PATH:-../frontend}"
ORIGIN="$(git remote get-url origin 2>/dev/null || true)" BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)"
for pair in "$BACK:backend" "$FRONT:frontend"; do
  dir="${pair%%:*}" name="${pair##*:}"
  if [ -d "$dir" ]; then
    cur="$(git -C "$dir" rev-parse --abbrev-ref HEAD)"
    if [ "$cur" != "$BRANCH" ]; then
      echo "$dir est sur « $cur », infra sur « $BRANCH » : bascule."
      { git -C "$dir" diff --quiet && git -C "$dir" diff --cached --quiet; } || { echo "$dir a des modifications locales : committez-les ou git stash, puis relancez."; exit 1; }
      git -C "$dir" fetch origin && git -C "$dir" switch "$BRANCH" && git -C "$dir" pull --ff-only
    else echo "$dir : présent ($cur)"; fi
    continue
  fi
  [ -n "$ORIGIN" ] || { echo "$dir manquant et pas de remote git pour le deviner : clonez-le à côté d'infra."; exit 1; }
  url="${ORIGIN/infra_/${name}_}"
  echo "Clonage de $url ($BRANCH) dans $dir"
  git clone --branch "$BRANCH" "$url" "$dir" || git clone "$url" "$dir"
done

step "Fichier .env"
if [ -f .env ]; then echo ".env présent : conservé tel quel."
else
  cp .env.example .env
  secret="$(openssl rand -hex 32 2>/dev/null || head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  sed -i.bak "s/^JWT_SECRET=.*/JWT_SECRET=$secret/" .env && rm -f .env.bak
  echo ".env créé depuis .env.example (JWT_SECRET aléatoire). Relisez-le : mots de passe Postgres / PgAdmin, ADMIN_EMAIL, Google (README)."
fi

# Compte administrateur : demandé s'il n'est pas réglé (le compte inscrit avec cet email devient admin s'il n'y en a encore aucun).
if ! grep -q '^ADMIN_EMAIL=' .env; then
  read -r -p "Email du compte administrateur (celui avec lequel vous vous inscrivez ou êtes déjà inscrit) : " admin
  [ -n "$admin" ] && printf '\nADMIN_EMAIL=%s\n' "$admin" >> .env && echo "ADMIN_EMAIL ajouté à .env."
fi

step "Construction et démarrage ($MODE)"
# Un seul migrateur à la fois : base d'abord, migrations, PUIS le reste (« up » relance le service migrator, qui ne trouve plus rien à faire).
"${DC[@]}" build
"${DC[@]}" up -d postgres redis
"${DC[@]}" run --rm migrator
"${DC[@]}" up -d

step "Attente du jeu sur $URL"
for _ in $(seq 1 60); do
  if curl -fsS -o /dev/null "$URL" 2>/dev/null; then printf '\n\033[1;32mPrêt : %s\033[0m\n' "$URL"; "${DC[@]}" ps; exit 0; fi
  sleep 3; printf '.'
done
echo; echo "Le jeu ne répond pas encore. Journaux : ${DC[*]} logs -f backend frontend"; exit 1
