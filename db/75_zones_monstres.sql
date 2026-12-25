SET search_path TO game_schema;
-- 75 : un monstre qui se déplace seul (IA, migration 74) entre dans la zone d'une structure comme un personnage ou une invocation :
-- effets d'entrée appliqués une fois, présence suivie dans zone_presence.
ALTER TABLE zone_presence DROP CONSTRAINT IF EXISTS zone_presence_target_kind_check;
ALTER TABLE zone_presence ADD CONSTRAINT zone_presence_target_kind_check CHECK (target_kind IN ('character', 'summon', 'monster'));
