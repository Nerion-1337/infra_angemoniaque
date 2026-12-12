---
title: Migration 54 : réparation en combinaisons, races (création / évolution), forum invisible aux autres races
slug: repair-races-forum-schema
status: done
updated: 2026-12-12
files:
  - db/54_reparation_choix_races_forum.sql
symbols:
  -
tests:
  - scripts/check-sql.sh
---
## Purpose
Réparation au choix, accès aux races par évolution, catégories de forum invisibles.

## Business rules
- `buildings.repair` : TABLEAU de combinaisons { ressource: quantité d'une réparation totale } ; l'ancien objet (53) devient la 1re ; défaut `[]`.
- `races.selectable` (défaut vrai) : proposée à la création. `races.access` ({groups}, défaut vide) : conditions d'évolution vers la race.
- `forum_categories.races_hidden` : réservée à certaines races ET invisible pour les autres.
- ADMIN_EMAIL : non ajouté à l'exemple d'environnement (fichier refusé par gitsave) ; il ne donne plus aucun droit (premier admin : `make <mode>-admin`).

## Gotchas
- Idempotent (conversion seulement si `repair` est encore un objet).

## Tests
Back : structRepair, raceEvolution, forumAccess.
