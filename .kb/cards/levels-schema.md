---
title: Migration 81 : niveaux des objets, sorts, structures et monstres
slug: levels-schema
status: done
updated: 2026-12-09
files:
  - db/81_niveaux.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma des niveaux (back card `entity-levels`).

## Business rules
- `items`, `spells`, `buildings`, `monsters` : `level_of` (base, CASCADE), `level` (1–100, 1 par défaut), `xp_cost` (≥ 0) ; unicité (level_of, level).
- `summons.level` (1) : niveau de l'invocation dans les niveaux de son type.
