---
title: Migration 54 : réparation en combinaisons, races (création / évolution), forum invisible aux autres races
slug: repair-races-forum-schema
status: done
updated: 2026-12-02
files:
  - db/54_reparation_choix_races_forum.sql
  - .env.example
symbols:
  -
tests:
  - scripts/check-sql.sh
---
## Purpose
Réparation au choix, accès aux races par évolution, catégories de forum invisibles ; ADMIN_EMAIL documenté.

## Business rules
- `buildings.repair` : TABLEAU de combinaisons { ressource: quantité d'une réparation totale } ; l'ancien objet (53) devient la 1re ; défaut `[]`.
- `races.selectable` (défaut vrai) : proposée à la création. `races.access` ({groups}, défaut vide) : conditions d'évolution vers la race.
- `forum_categories.races_hidden` : réservée à certaines races ET invisible pour les autres.
- `.env.example` : ADMIN_EMAIL (le compte inscrit ou connecté avec cet email devient admin tant qu'aucun admin n'existe).

## Gotchas
- Idempotent (conversion seulement si `repair` est encore un objet).

## Tests
Back : structRepair, raceEvolution, forumAccess.
