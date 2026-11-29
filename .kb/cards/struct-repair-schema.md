---
title: Migration 53 : régénération et réparation des structures
slug: struct-repair-schema
status: done
updated: 2026-11-29
files:
  - db/53_regen_reparation_structures.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Une structure regagne des points chaque heure et un joueur peut la réparer contre des ressources.

## Business rules
- `buildings.recovery` (≥ 0) : points de structure rendus par heure, jusqu'au maximum ; 0 = aucune.
- `buildings.repair` JSONB { ressource: quantité } : coût d'une réparation TOTALE (de 1 point au maximum) ; {} = non réparable.
- Les deux colonnes sont héritées du type de structure (individualisables).

## Gotchas
- Idempotent (`ADD COLUMN IF NOT EXISTS`).

## Tests
Back : `test/integration/structRepair.test.ts`.
