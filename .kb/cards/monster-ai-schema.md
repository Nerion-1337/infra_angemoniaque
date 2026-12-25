---
title: Migrations 74-78 : IA des monstres (zones par type, point d'attache, menaces, réglages généraux)
slug: monster-ai-schema
status: done
updated: 2026-12-08
files:
  - db/74_ia_monstres.sql
  - db/75_zones_monstres.sql
  - db/76_monstres_cases.sql
  - db/77_ia_par_monstre.sql
  - db/78_vol_sol.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma de l'IA des monstres, partie 1 (back card `monster-ai`).

## Business rules
- `monsters.ai_aggro|ai_combat|ai_flee` (cases 0–50) et `ai_flee_hp` (% 0–100), NULL = valeur générale ; `ai_home_x|ai_home_y` = point d'attache (NULL = case actuelle au prochain pas).
- `monster_threats(monster_id, character_id, at)` : qui a attaqué quel monstre ; cascade à la suppression du monstre ou du personnage.
- `game_config.monster_ai` inséré DÉSACTIVÉ (`enabled:false`, 10 s, aggro 3, combat 6, fuite 8, 20 %) ; `ON CONFLICT DO NOTHING` garde un réglage existant.
- 75 : `zone_presence.target_kind` accepte 'monster' (effets d'entrée de zone pour un monstre qui se déplace seul).
- 76 : `monsters.ground_immune` (type insensible aux dégâts des cases, défaut faux) et `monsters.burn_until` (brûlure du volcan d'un monstre au sol).
- 77 : `monsters.ai_enabled` (IA attribuée par monstre, défaut faux) ; clé `enabled` retirée de `game_config.monster_ai` ; ancrage initialisé à la case actuelle des monstres déjà posés.
- 78 : `monsters.airborne`, `summons.airborne` (en vol, défaut vrai), `monsters.air_toggle_cost` ; fonction `loco_air(locomotion, airborne)` ; `pos_air_of` suit l'état ; triggers de rafraîchissement sur `monsters(locomotion, airborne)` et `summons(airborne)`.
- Idempotente (`IF NOT EXISTS`) ; commence par `SET search_path TO game_schema` (sans lui : « relation monsters does not exist »).

## Tests
Appliquée par le migrateur (dev et stack de test) ; couverte par `test/integration/monsterAi.test.ts` côté back.
