#!/usr/bin/env bash
# API du jeu réservée à l'agent (back routes/agent.ts), appelée EN LOCAL (127.0.0.1:3000, Nginx la refuse depuis Internet).
# Jeton lu dans ~/.config/angemoniaque-agent.env (AGENT_TOKEN=…, droits 600) : jamais affiché, jamais en argument visible.
#   api.sh bugs [depuis-ISO]            signalements ouverts (ou mis à jour depuis la date), JSON
#   api.sh findings                     constats déjà déposés (pour regrouper les demandes par thème)
#   api.sh add <fichier.json>           dépose un constat : {kind, title, summary, reproducible?, solution?, prompt?, theme?, reportIds[]}
#   api.sh update <id> <fichier.json>   complète un constat (mêmes champs, sans kind)
set -euo pipefail
# shellcheck disable=SC1090
source "$HOME/.config/angemoniaque-agent.env"
B=http://127.0.0.1:3000; H=(-H "X-Agent-Token: $AGENT_TOKEN" -H 'Content-Type: application/json' -sS --fail-with-body)
case "${1:-}" in
  bugs) curl "${H[@]}" "$B/agent/bugs${2:+?since=$2}" ;;
  findings) curl "${H[@]}" "$B/agent/findings" ;;
  add) [ -f "${2:-}" ] || { echo "fichier JSON manquant" >&2; exit 2; }; curl "${H[@]}" -X POST --data @"$2" "$B/agent/findings" ;;
  update) [[ "${2:-}" =~ ^[0-9]+$ && -f "${3:-}" ]] || { echo "usage : api.sh update <id> <fichier.json>" >&2; exit 2; }; curl "${H[@]}" -X PUT --data @"$3" "$B/agent/findings/$2" ;;
  *) echo "usage : api.sh bugs [depuis] | findings | add <json> | update <id> <json>" >&2; exit 2 ;;
esac
