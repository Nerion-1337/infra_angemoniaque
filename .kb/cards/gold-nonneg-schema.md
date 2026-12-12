---
title: Migration 88 : or et réserve de boutique jamais négatifs (audit de sécurité, double dépense)
slug: gold-nonneg-schema
status: done
updated: 2026-12-12
files:
  - db/88_or_jamais_negatif.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Filet de sécurité en base contre la double dépense : deux achats simultanés ne peuvent plus créer d'or ni vider une réserve en dessous de 0.

## Business rules
- `characters.gold` : contrainte `characters_gold_nonneg` (gold >= 0) ; les soldes négatifs existants sont ramenés à 0 avant de la poser.
- `items.shop_stock` : contrainte `items_shop_stock_nonneg` (NULL = illimité, sinon >= 0) ; valeurs négatives ramenées à 0.
- Rejouable (DROP CONSTRAINT IF EXISTS) ; rattrapée sur une base existante par `scripts/migrate.sh` (fichier sans marqueur : appliqué s'il manque).
- Le back traduit une violation de `characters_gold_nonneg` en 409 « Or insuffisant » ; la protection principale est le verrou du personnage (`ownChar` … FOR UPDATE).

## Gotchas
- Une requête qui retirerait trop d'or échoue désormais (erreur 23514) au lieu de laisser un solde négatif : toute nouvelle dépense doit vérifier l'or sous le verrou du personnage.

## Tests
- back `test/integration/doubleSpend.test.ts` (achats simultanés, refus d'un solde négatif) ; `scripts/check-sql.sh` (application sur base vierge).
