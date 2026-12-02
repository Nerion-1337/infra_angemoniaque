---
title: Migration 56 : invocations en réserve, sorts individuels, règle map_players
slug: summon-reserve-schema
status: done
updated: 2026-12-02
files:
  - db/56_invocations_reserve.sql
symbols:
  -
tests:
  - scripts/check-sql.sh
---
## Purpose
Garder une invocation rappelée et lui donner des sorts propres ; règle des joueurs visibles sur la carte.

## Business rules
- `summons.recalled_at` (NULL = sur la carte ou montée ; sinon en réserve, sans position).
- `summon_spells` (summon_id, spell_id, mode active / passive), supprimés avec l'invocation ou le sort.
- `game_config.map_players` = `[]` par défaut (aucune race ne voit les autres joueurs).

## Tests
Back : `test/integration/summonReserve.test.ts`.
