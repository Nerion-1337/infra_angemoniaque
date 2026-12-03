---
title: Migration 60 : icône des structures
slug: structure-icon-schema
status: done
updated: 2026-12-03
files:
  - db/60_icones_structures.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Icône d'une structure (admin Structures › Apparence), à côté de son design 3D (`model`, migration 50).

## Business rules
- `buildings.icon` : clé en minuscules [a-z0-9_] (1-40) ou NULL (= celle du design côté front) ; CHECK `chk_building_icon`.
- Héritée du type par le back (`INHERIT` de game/structTypes.ts), comme `model`.

## Gotchas
- Idempotente (ADD COLUMN IF NOT EXISTS, contrainte ajoutée une fois) ; commence par `SET search_path TO game_schema;`.

## Tests
Jouée par le migrator de la stack de test ; intégration back `test/integration/structTypes.test.ts`.
