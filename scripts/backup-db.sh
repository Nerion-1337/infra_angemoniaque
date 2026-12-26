#!/usr/bin/env bash
# Sauvegarde SQL compressée dans infra/backups/ (14 dernières gardées). Usage : ./scripts/backup-db.sh [dev|prod]
# Restauration : gunzip -c backups/<fichier>.sql.gz | docker compose -f docker-compose.<env>.yml exec -T postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB"'
set -euo pipefail
cd "$(dirname "$0")/.."
ENV="${1:-dev}"; mkdir -p backups; FILE="backups/angemoniaque_${ENV}_$(date +%Y%m%d_%H%M%S).sql.gz"
# -T : sans terminal (avec -t, le dump recevait des fins de ligne CRLF et devenait inutilisable) ; identifiants lus DANS le conteneur.
docker compose -f "docker-compose.$ENV.yml" exec -T postgres sh -c 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' | gzip > "$FILE"
ls -1t backups/angemoniaque_"${ENV}"_*.sql.gz | tail -n +15 | xargs -r rm --
echo "Sauvegarde : $FILE"
