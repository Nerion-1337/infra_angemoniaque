---
title: Migration 85 : mode d'IA par monstre (règles ou apprise)
slug: ai-mode-schema
status: done
updated: 2026-12-10
files:
  - db/85_ia_apprise.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
IA des monstres apprise par renforcement (back `ml/`, `src/game/monsterRl.ts`), choisie par monstre posé.

## Business rules
- `monsters.ai_mode` TEXT NOT NULL DEFAULT 'rules', CHECK IN ('rules', 'learned') : 'learned' = le modèle décide en combat ; hors combat et pour toute action impossible, les règles.
- Ne remplace pas `ai_enabled` : un monstre sans IA attribuée reste passif quel que soit son mode.

## Tests
back `test/integration/monsterAi.test.ts` (réglage admin, action permise, retour au point d'attache).
