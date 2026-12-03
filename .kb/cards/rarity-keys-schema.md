---
title: Migration 57 : rareté des objets ramenée aux clés
slug: rarity-keys-schema
status: done
updated: 2026-12-03
files:
  - db/57_rarete_cles.sql
tests:
  - scripts/check-sql.sh
---
## Purpose
Les objets d'origine (02_extra) portaient le libellé de rareté (« Rare », « Épique ») au lieu de la clé : filtre de rareté et pastille faux.

## Business rules
- `items.rarity` reste du texte libre (anciennes données), mais doit valoir une clé : commun, rare, epique, legendaire, divin, unique.
- La migration convertit les libellés connus ; idempotente (ne touche que les libellés).

## Gotchas
- Toute migration commence par `SET search_path TO game_schema;` (sinon « relation items does not exist » et Postgres de test ne démarre pas).
