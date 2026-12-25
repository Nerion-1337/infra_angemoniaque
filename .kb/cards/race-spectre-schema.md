---
title: Migrations 82-84 : race Spectre (transformation des humains)
slug: race-spectre-schema
status: done
updated: 2026-12-24
files:
  - db/82_race_spectre.sql
  - db/83_spectre_couleur.sql
  - db/84_spectre_apparences.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Race Spectre demandée le 2026-12-10 (back test `spectreControl.test.ts`).

## Business rules
- `races` : clé `spectre`, non choisissable à la création, accès par transformation pour la race `human` (depuis la 98 : mort au cercle du Monde des Morts, voir `death-teleport-schema`), `phys_pct` 50, `magic_pct` 150 ; caractéristiques de base et zone d'apparition copiées des humains.
- `specializations` : rangs des humains copiés pour `spectre` (seulement s'il n'en a aucun).
- (83) Couleur du Spectre : noir `#292929` (si elle n'a pas été changée en admin).
- (84) Apparences 3D (front `lib/heroLooks.js`) : race et rangs 1-2 `spectre` (soldat), 3-4 `spectre_reaper` (Faucheuse), 5 `spectre_death` (la Mort) ; seulement si aucune n'est choisie.
