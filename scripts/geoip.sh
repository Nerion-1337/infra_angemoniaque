#!/usr/bin/env bash
# Base de localisation des IP (admin › Joueurs › Comptes) : « IP to City Lite » de DB-IP (licence CC BY 4.0, https://db-ip.com),
# publiée chaque mois. Téléchargée dans geo/dbip-city-lite.mmdb si absente ou vieille de plus de 35 jours ; lue par le back (/geo, lecture seule).
# Sans réseau : l'ancienne base est gardée (ou l'admin affiche les IP sans localisation). Appelée par update.sh.
set -uo pipefail
cd "$(dirname "$0")/.."
F=geo/dbip-city-lite.mmdb
mkdir -p geo
if [ -f "$F" ] && [ -z "$(find "$F" -mtime +35)" ]; then echo "Base de localisation des IP à jour"; exit 0; fi
for m in "$(date +%Y-%m)" "$(date -d '1 month ago' +%Y-%m)"; do
  if curl -fsSL -m 600 "https://download.db-ip.com/free/dbip-city-lite-$m.mmdb.gz" -o geo/dl.mmdb.gz && gunzip -f geo/dl.mmdb.gz; then
    mv -f geo/dl.mmdb "$F"; echo "Base de localisation des IP : DB-IP $m"; exit 0
  fi
done
echo "Base de localisation des IP non téléchargée (réseau ?) : l'admin affichera les IP sans pays ni ville." >&2
exit 0
