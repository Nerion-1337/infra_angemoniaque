#!/usr/bin/env bash
# Mise à jour des outils d'administration (Portainer LTS, PgAdmin) : télécharge la dernière image et ne recrée le conteneur que si elle a changé.
# Lancé chaque semaine par cron ; à installer une fois par serveur : ./scripts/update-tools.sh --install-cron
# Données de Portainer sauvegardées avant chaque changement (backups/portainer-*.tar.gz, 4 dernières gardées).
set -euo pipefail
cd "$(dirname "$0")/.."
DC=(docker compose -f docker-compose.prod.yml)
if [ "${1:-}" = --install-cron ]; then
  mkdir -p backups; line="17 4 * * 0 $PWD/scripts/update-tools.sh >> $PWD/backups/update-tools.log 2>&1"
  { crontab -l 2>/dev/null | grep -vF "$PWD/scripts/update-tools.sh" || true; echo "$line"; } | crontab -
  echo "Installé : $line"; exit 0
fi
exec 9>/tmp/angemoniaque-update.lock; flock 9   # jamais en même temps qu'un déploiement (update.sh prod)
umask 077; mkdir -p backups; rc=0
update() {   # $1 = service, $2 = adresse locale à tester
  local s=$1 url=$2 id image
  "${DC[@]}" pull -q "$s"
  id="$("${DC[@]}" ps -aq "$s")"; image="$("${DC[@]}" config --images "$s" | head -1)"
  if [ -n "$id" ] && [ "$(docker inspect -f '{{.Image}}' "$id")" = "$(docker image inspect -f '{{.Id}}' "$image")" ]; then echo "$(date -Is) $s : à jour"; return 0; fi
  if [ "$s" = portainer ] && [ -n "$id" ]; then
    "${DC[@]}" stop portainer
    docker run --rm --volumes-from "$id:ro" postgres:16 tar cz -C /data . > "backups/portainer-$(date +%F-%H%M%S).tar.gz" || { "${DC[@]}" start portainer; echo "$(date -Is) portainer : sauvegarde impossible, mise à jour annulée" >&2; return 1; }
    ls -1t backups/portainer-*.tar.gz | tail -n +5 | xargs -r rm -f --
  fi
  "${DC[@]}" up -d --no-deps "$s"
  for _ in $(seq 1 30); do curl -fsS -o /dev/null -m 3 "$url" 2>/dev/null && { echo "$(date -Is) $s : mis à jour"; return 0; }; sleep 2; done
  echo "$(date -Is) $s : ne répond pas après la mise à jour ($url)" >&2; return 1
}
update portainer http://127.0.0.1:9000/api/system/status || rc=1
update pgadmin http://127.0.0.1:5050/misc/ping || rc=1
exit $rc
