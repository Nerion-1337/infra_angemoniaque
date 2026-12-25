---
title: Migration 86 : sorts des monstres (délais, bonus temporaires, Onde de choc, Second souffle)
slug: monster-spells-schema
status: done
updated: 2026-12-10
files:
  - db/86_sorts_monstres.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Les monstres lancent leurs sorts actifs (back `src/game/monsterSpells.ts`).

## Business rules
- `monster_spell_cooldowns(monster_id, spell_id, ready_at)` : délai avant de relancer, par monstre.
- `monster_buffs(monster_id, stat, delta, source, expires_at)` : caractéristique d'un monstre modifiée pour une durée, rétablie au tick.
- Sorts créés s'ils n'existent pas (par nom) : « Onde de choc » (zone, portée 3, rayon 1, 30 dégâts, 10 d'énergie, délai 24 h) ; « Second souffle » (sur soi : +80 PV, +40 énergie, +5 force pendant 3 h, délai 96 h). Hors boutique.
- Liés en actif à tous les types de monstres (`level_of` nul, sans prototype), sauf ceux qu'un sort d'invocation fait apparaître.
