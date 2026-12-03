---
title: Migration 58 : couleur de chaque race
slug: race-color-schema
status: done
updated: 2026-12-03
files:
  - db/58_couleur_races.sql
tests:
  - scripts/check-sql.sh
---
## Purpose
Donner à chaque race sa couleur (réglée dans l'admin, appliquée partout en jeu).

## Business rules
- `races.color` (existante) remplie avec les couleurs du jeu (#d9b47a humain, #ec623c démon, #bfe4ff ange, #b28cff néphilim) quand elle est vide ou pas au format #rrggbb ; une couleur déjà réglée est gardée.
