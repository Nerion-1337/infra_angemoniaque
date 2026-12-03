---
title: Migration 52 : annonces de ressources au marché, sorts de la boutique convertis en parchemins
slug: market-scrolls-schema
status: done
updated: 2026-11-29
files:
  - db/52_marche_parchemins_de_sort.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Un sort ne se vend plus : le marché accepte objets et ressources, la boutique vend des parchemins de sort.

## Business rules
- `market_listings.res_key`, `qty` (≥ 1) ; annonces de sorts non vendues annulées (sort rendu au vendeur).
- Chaque sort `shop` sans parchemin reçoit un objet « Parchemin : <sort> » (slot scroll, data.kind spell_scroll, même prix et races, réserve 999) et sa recette ; `spells.shop` passe à faux.

## Gotchas
- Une seule fois (gardée par la colonne `res_key`).

## Tests
`scripts/check-sql.sh`.
