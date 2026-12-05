SET search_path TO game_schema;
-- 2026-12-04 : boucliers (sorts) et avatar par défaut de chaque race. Idempotente.
-- 1. Bouclier : énergie (encaisse dégâts physiques et magiques à la place de la cible), maximum, régénération par heure ;
--    disparaît à l'échéance du sort qui l'a posé (until), même s'il lui reste de l'énergie. Un même sort : renouvelé.
CREATE TABLE IF NOT EXISTS shields (
  id SERIAL PRIMARY KEY,
  target_kind TEXT NOT NULL CHECK (target_kind IN ('character', 'monster', 'summon', 'building')),
  target_id INT NOT NULL,
  spell_id INT REFERENCES spells(id) ON DELETE CASCADE,
  energy INT NOT NULL CHECK (energy >= 0),
  energy_max INT NOT NULL CHECK (energy_max > 0),
  regen_per_h INT NOT NULL DEFAULT 0 CHECK (regen_per_h >= 0),
  until TIMESTAMPTZ);
CREATE UNIQUE INDEX IF NOT EXISTS uq_shields_target_spell ON shields(target_kind, target_id, spell_id) WHERE spell_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_shields_target ON shields(target_kind, target_id);
-- 2. Avatar par défaut d'une race (image, admin Races & rangs) ; sans image : avatar dessiné du jeu.
ALTER TABLE races ADD COLUMN IF NOT EXISTS default_portrait TEXT;
