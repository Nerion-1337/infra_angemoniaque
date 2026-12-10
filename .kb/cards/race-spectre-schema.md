---
title: Migrations 82-83 : race Spectre (transformation des humains)
slug: race-spectre-schema
status: done
updated: 2026-12-10
files:
  - db/82_race_spectre.sql
  - db/83_spectre_couleur.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Race Spectre demandée le 2026-12-10 (back test `spectreControl.test.ts`).

## Business rules
- `races` : clé `spectre`, non choisissable à la création, accès par transformation pour la race `human` (aucune autre condition : à compléter en admin), `phys_pct` 50, `magic_pct` 150 ; caractéristiques de base et zone d'apparition copiées des humains.
- `specializations` : rangs des humains copiés pour `spectre` (seulement s'il n'en a aucun).
- (83) Couleur du Spectre : noir `#18181f` (si elle n'a pas été changée en admin).
