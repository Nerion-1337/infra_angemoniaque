---
title: Migration 51 : rayon des bonus d'une structure
slug: bonus-radius-schema
status: done
updated: 2026-11-28
files:
  - db/51_rayon_bonus_structures.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Permettre aux bonus d'une structure (armure, armure magique, vue, portée) de s'appliquer aux personnages autour d'elle, pas seulement à l'occupant de sa case.

## Business rules
- `buildings.bonus_radius` (0–100, défaut 0 = seulement l'occupant d'une structure occupable).

## Gotchas
- Idempotente.

## Tests
`scripts/check-sql.sh`.
