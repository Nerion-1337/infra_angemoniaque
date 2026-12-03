---
title: Migration 59 : raretés réglables (game_config.rarities), CHECK retirés
slug: rarities-config-schema
status: done
updated: 2026-12-03
files:
  - db/59_raretes_reglables.sql
tests:
  - scripts/check-sql.sh
---
## Purpose
Rendre les raretés réglables depuis l'admin.

## Business rules
- `game_config.rarities` = liste par défaut (6 raretés, couleurs historiques), jamais écrasée si déjà réglée.
- CHECK `spells_rarity_check` et `chk_monster_rarity` retirés : la liste fait foi (API admin).
