---
title: Migrations 98-99 : morts des personnages, condition du Spectre
slug: death-teleport-schema
status: done
updated: 2026-12-24
files:
  - db/98_mort_races_teleportation.sql
  - db/99_energie_teleportation.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Support du lot « mort en un lieu, races par carte, téléportation » (back, fiche `death-teleport`).

## Business rules
- `character_deaths` : une ligne par mort (personnage, race à ce moment, carte, case, date) ; supprimée avec le personnage.
- Spectre : la condition « mort au cercle (carte 3, 21 / 13, rayon 2) » est ajoutée seulement à la CRÉATION de la table et si son accès est resté celui d'origine (Humain, rien d'autre). Rejouer la migration n'écrase donc jamais un réglage admin.
- (99) Sorts de téléportation créés avec la 98 : énergie propre reportée dans `spells.energy_cost`, coût total gardé ; rejouable.
- Sans colonne : `race_pvp` (game_config) et la téléportation (`spells.effects`).
