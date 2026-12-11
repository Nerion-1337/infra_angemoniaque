---
title: Migration 87 : IA berserker (mode et activation automatique)
slug: berserker-schema
status: done
updated: 2026-12-11
files:
  - db/87_ia_berserker.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
2e modèle d'IA des monstres (back `monsterRl.ts`) : il voit aussi la vie, l'énergie et l'équipement des joueurs.

## Business rules
- `monsters.ai_mode` accepte 'berserker' (contrainte `monsters_ai_mode_check` refaite : rules | learned | berserker).
- `monsters.ai_berserk_when` JSONB (défaut []) : [{ kind: item|spell|resource, ref, min }] ; toutes remplies (au moins `min` exemplaires chez les joueurs) → le monstre combat en berserker, quel que soit son mode.
