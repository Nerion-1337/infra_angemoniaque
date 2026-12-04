SET search_path TO game_schema;
-- Effets de zone des structures (2026-12-04) : idempotente.
-- 1. Un même sort ne s'additionne plus sur une cible : une ligne par (cible, sort) ; un nouveau coup RENOUVELLE le délai.
DELETE FROM spell_dots d USING spell_dots o
  WHERE d.spell_id IS NOT NULL AND o.spell_id = d.spell_id AND o.target_kind = d.target_kind AND o.target_id = d.target_id
    AND (o.until > d.until OR (o.until = d.until AND o.id > d.id));
CREATE UNIQUE INDEX IF NOT EXISTS uq_spell_dots_target_spell ON spell_dots(target_kind, target_id, spell_id) WHERE spell_id IS NOT NULL;
-- 2. Présence dans la zone d'une structure : entrer dans la zone applique l'instantané de ses sorts continus ; s'y déplacer, non ;
--    en sortir puis y revenir, de nouveau.
CREATE TABLE IF NOT EXISTS zone_presence (
  building_id INT NOT NULL REFERENCES buildings(id) ON DELETE CASCADE,
  target_kind TEXT NOT NULL CHECK (target_kind IN ('character', 'summon')),
  target_id INT NOT NULL,
  since TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (building_id, target_kind, target_id));
CREATE INDEX IF NOT EXISTS idx_zone_presence_target ON zone_presence(target_kind, target_id);
