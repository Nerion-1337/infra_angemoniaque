---
title: Migration 79 : invocation unique, énergie divine des invocations, sensibilité de race, XP de structure attaquée, entretien des sorts
slug: lot79-schema
status: done
updated: 2026-12-09
files:
  - db/79_monstres_races_sorts.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma des options du lot du 2026-12-09 (back card `lot79-options`).

## Business rules
- `monsters.summon_unique` (faux par défaut) ; `summons.divine_energy_max/current` (0) ; `races.phys_pct/magic_pct` (100, 0–1000) ; `buildings.xp_attacked` (0) ; `spells.upkeep_per_h` (0).
- `spell_upkeeps(caster_id, spell_id, per_h > 0, until NULL = sans échéance, summon_id)` : supprimé avec le lanceur, le sort ou l'invocation (CASCADE).
