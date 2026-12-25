#!/usr/bin/env bash
# Une passe de l'agent de maintenance (cron de claude-agent, ex. « 17 */2 * * * /home/claude-agent/work/infra/agent/run.sh »).
# Met à jour ses copies du code (main), puis lance Claude Code sans interface, avec SEULEMENT les outils listés ci-dessous
# (mode dontAsk : tout le reste est refusé sans question). Journal : ~/logs/ (30 derniers gardés).
set -euo pipefail
W="$HOME/work"; mkdir -p "$HOME/logs" "$HOME/notes" "$W/backend/test/agent"
exec 9>"$HOME/.agent.lock"; flock -n 9 || { echo "passe précédente encore en cours"; exit 0; }
LOG="$HOME/logs/run-$(date +%Y%m%d-%H%M).log"
for r in infra backend frontend; do git -C "$W/$r" pull --ff-only -q || echo "git pull $r impossible" >>"$LOG"; done
cd "$W"
ALLOWED='Read,Grep,Glob,Edit(backend/test/agent/**),Write(backend/test/agent/**),Write(~/notes/**),Bash(sudo /usr/local/sbin/ange-ops:*),Bash(./infra/agent/api.sh:*),Bash(git log:*),Bash(git diff:*),Bash(ls:*),Bash(date:*)'
timeout 45m claude -p "$(cat "$W/infra/agent/CLAUDE.md")

Fais une passe maintenant (date : $(date -Is)). Dernière passe : $(cat "$HOME/.last-run" 2>/dev/null || echo jamais)." \
  --permission-mode dontAsk --allowedTools "$ALLOWED" --max-turns 80 >>"$LOG" 2>&1 && date -Is > "$HOME/.last-run"
sudo /usr/local/sbin/ange-ops staging down >>"$LOG" 2>&1 || true
ls -1t "$HOME"/logs/run-*.log | tail -n +31 | xargs -r rm --
