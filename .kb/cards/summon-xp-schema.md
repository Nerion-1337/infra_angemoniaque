---
title: Migration 80 : expérience des invocations
slug: summon-xp-schema
status: done
updated: 2026-12-09
files:
  - db/80_xp_monstres.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma de l'expérience des invocations (back card `summon-xp`).

## Business rules
- `monsters.xp_enabled` (faux), `xp_per_h`, `xp_unarmed` (0), `xp_keep` (faux) ; `summons.xp` (0), `summons.upgrades` ({}).
- `summon_progress(owner_id, monster_id)` : XP et améliorations gardées à la mort pour la prochaine invocation du même type par le même maître.
