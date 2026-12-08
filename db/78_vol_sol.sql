SET search_path TO game_schema;
-- 78 : une créature qui combine le vol avec un autre déplacement (sol / eau) passe d'un état à l'autre.
-- `airborne` = en vol (défaut vrai : comportement d'avant, un type avec 'air' volait toujours) ; une créature seulement volante vole toujours.
-- La couche (positions.air) suit l'état : en vol = 1 énergie par case, insensible aux cases ; au sol = coûts et dégâts des cases.
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS airborne BOOLEAN NOT NULL DEFAULT true;
ALTER TABLE summons  ADD COLUMN IF NOT EXISTS airborne BOOLEAN NOT NULL DEFAULT true;
-- Énergie pour décoller / se poser, réglée sur le TYPE (payée par la créature).
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS air_toggle_cost INT NOT NULL DEFAULT 0 CHECK (air_toggle_cost >= 0);
CREATE OR REPLACE FUNCTION loco_air(l TEXT[], airborne BOOLEAN) RETURNS BOOLEAN LANGUAGE sql IMMUTABLE AS $$
  SELECT 'air' = ANY(COALESCE(l, '{land}')) AND (COALESCE(l, '{land}') <@ ARRAY['air'] OR COALESCE(airborne, true)) $$;
CREATE OR REPLACE FUNCTION pos_air_of(p_monster INT, p_summon INT, p_char INT) RETURNS BOOLEAN LANGUAGE sql STABLE AS $$
  SELECT COALESCE(CASE
    WHEN p_monster IS NOT NULL THEN (SELECT loco_air(m.locomotion, m.airborne) FROM monsters m WHERE m.id = p_monster)
    WHEN p_summon  IS NOT NULL THEN (SELECT loco_air(t.locomotion, s.airborne) FROM summons s JOIN monsters t ON t.id = s.monster_id WHERE s.id = p_summon)
    WHEN p_char    IS NOT NULL THEN (SELECT loco_air(t.locomotion, s.airborne) FROM characters c JOIN summons s ON s.id = c.riding_summon_id JOIN monsters t ON t.id = s.monster_id WHERE c.id = p_char)
  END, false) $$;
DROP TRIGGER IF EXISTS pos_air_monster ON monsters;
CREATE TRIGGER pos_air_monster AFTER UPDATE OF locomotion, airborne ON monsters FOR EACH ROW
  WHEN (OLD.locomotion IS DISTINCT FROM NEW.locomotion OR OLD.airborne IS DISTINCT FROM NEW.airborne) EXECUTE FUNCTION trg_pos_air_refresh_monster();
CREATE OR REPLACE FUNCTION trg_pos_air_refresh_summon() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN UPDATE positions SET air = air WHERE summon_id = NEW.id OR character_id IN (SELECT id FROM characters WHERE riding_summon_id = NEW.id); RETURN NEW; END $$;
DROP TRIGGER IF EXISTS pos_air_summon ON summons;
CREATE TRIGGER pos_air_summon AFTER UPDATE OF airborne ON summons FOR EACH ROW WHEN (OLD.airborne IS DISTINCT FROM NEW.airborne) EXECUTE FUNCTION trg_pos_air_refresh_summon();
