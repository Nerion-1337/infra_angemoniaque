---
title: Migration 61 — structures (sorts liés, portée, armure magique, rareté, portails), coût en énergie des objets, équipement des invocations, objets au sol
slug: structures-zone-schema
status: done
updated: 2026-12-04
files:
  - db/61_structures_sorts_portee.sql
  - db/62_verrou_equipement.sql
  - db/63_sorts_v2.sql
  - db/64_zones_presence.sql
  - db/65_usines_stock.sql
  - db/66_boucliers_avatars.sql
  - db/67_modes_attaque.sql
  - db/68_coffre_guilde.sql
  - db/69_droits_forum_guilde.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma du lot du 2026-12-04 (idempotent).

## Business rules
- (68) Coffre de la capitale de guilde distinct : `characters.guild_chest_size` (10), `guild_chest_gold` (≥ 0), `guild_chest_resources` ; `character_items.chest_kind` ('race' | 'guild', défaut 'race', sens seulement si `in_chest`) ; `market_listings.guild_id` (NULL = toute la race ; FK guilds, ON DELETE CASCADE).
- (69) Droits du forum de guilde : clés `create_categories` et `set_rights` ajoutées aux `guild_ranks.permissions` existants, copiées de `create_topics` (idempotente : seulement les rangs sans `create_categories`).
- Migration 66 : table shields (cible, sort, énergie, max, régénération, échéance ; unique par cible et sort) ; races.default_portrait.
- Migration 65 : buildings.storage_cap (≥ 0, hérité du type) et buildings.stock (JSONB, propre à la structure posée) : usines.
- Migration 64 : spell_dots unique par (cible, sort) quand le sort est connu (doublons supprimés : la plus longue gardée) ; table zone_presence (structure, cible) pour l'effet d'entrée dans une zone.
- Migration 63 : spells/items cap_mode, cap_value, conditions ; characters.pact_cap ; spell_dots.heal_per_h (montants ≥ 0) ; races.allies ; recipes.races, min_rank ; entity_spells.affects ∈ {scope, others} (« all » → scope) ; buildings.scope + race_guild ; sorts historiques et effets v1 convertis ; type de monstre « Golem d’Éther » ; items.quantity_max > 0 → plafond « nombre ». (9I, 2026-12-30 : `races.allies` supprimé ; 9G : `usable_by` = clés de races, aussi sur monsters ; 9H : premier équipement, sorts et outils)
- Migration 62 : summon_items.equipped_at (verrou d'équipement des invocations ; délais dans game_config equip_lock_h / summon_equip_lock_h, défaut 12 h).
- buildings : magic_armor, rarity (CHECK des 5 raretés), scope (race|self|guild|all), scope_choices TEXT[] (⊂ ces valeurs), portal_to (→ buildings, SET NULL).
- entity_spells.affects (scope|others|all, défaut scope).
- Bonus généraux (bonus_armor/magic_armor/see/range) convertis en sort « Aura : <nom> » (continu, touche tous, description de reprise) puis remis à 0 ; types d'abord ; structure posée qui suit son type : rien (elle hérite) ; aux bonus individuels : reçoit les sorts du type sauf l'aura du type, puis la sienne.
- items.energy_cost (0..1000, NULL = défaut) ; summon_items (summon_id, slot) PK ; index des objets au sol (positions.item_id).

## Gotchas
- Rejouer la migration ne recrée pas d'aura (les bonus sont déjà à 0).

## Tests
Simulation manuelle de la conversion (type, structure qui suit, structure aux bonus individuels) sur la stack de test ; tests d'intégration back struct-zone et summon-gear.
- 67 : `monsters.attack_modes` (corps à corps / distance / sort, deux sens ; {} = tout permis) ; `accounts.last_character_id`, `forum_topics.character_id`, `forum_posts.character_id` (personnage auteur, ON DELETE SET NULL).
