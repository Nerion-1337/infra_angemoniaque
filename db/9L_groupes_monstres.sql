SET search_path TO game_schema;
-- 9L (2027-01-01) : groupes de monstres posés, et monstres posés totalement indépendants de leur type.
-- 1) Groupe : réunit des monstres posés (un seul groupe par monstre) ; supprimé avec son dernier membre.
CREATE TABLE IF NOT EXISTS monster_groups (id SERIAL PRIMARY KEY, name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 80), created_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE UNIQUE INDEX IF NOT EXISTS monster_groups_name_uq ON monster_groups(lower(name));
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS group_id INT REFERENCES monster_groups(id) ON DELETE SET NULL;
CREATE INDEX IF NOT EXISTS monsters_group_idx ON monsters(group_id) WHERE group_id IS NOT NULL;
CREATE OR REPLACE FUNCTION trg_monster_group_empty() RETURNS trigger LANGUAGE plpgsql SET search_path = game_schema AS $$
BEGIN DELETE FROM monster_groups g WHERE g.id = OLD.group_id AND NOT EXISTS (SELECT 1 FROM monsters m WHERE m.group_id = g.id); RETURN NULL; END $$;
DROP TRIGGER IF EXISTS monster_group_left ON monsters;
CREATE TRIGGER monster_group_left AFTER UPDATE OF group_id ON monsters FOR EACH ROW WHEN (OLD.group_id IS NOT NULL AND OLD.group_id IS DISTINCT FROM NEW.group_id) EXECUTE FUNCTION trg_monster_group_empty();
DROP TRIGGER IF EXISTS monster_group_gone ON monsters;
CREATE TRIGGER monster_group_gone AFTER DELETE ON monsters FOR EACH ROW WHEN (OLD.group_id IS NOT NULL) EXECUTE FUNCTION trg_monster_group_empty();

-- 2) Ce que les monstres déjà posés lisaient encore chez leur type est recopié sur eux (déplacement, cases, zones d'IA, sorts, équipement).
UPDATE monsters i SET locomotion = p.locomotion, air_toggle_cost = p.air_toggle_cost, ground_immune = i.ground_immune OR p.ground_immune, model = COALESCE(i.model, p.model), icon = COALESCE(i.icon, p.icon),
  ai_aggro = COALESCE(i.ai_aggro, p.ai_aggro), ai_combat = COALESCE(i.ai_combat, p.ai_combat), ai_flee = COALESCE(i.ai_flee, p.ai_flee), ai_flee_hp = COALESCE(i.ai_flee_hp, p.ai_flee_hp)
  FROM monsters p WHERE p.id = NULLIF(i.data->>'prototype', '')::int AND p.id <> i.id;
INSERT INTO monster_spells(monster_id, spell_id, mode, target, radius) SELECT i.id, s.spell_id, s.mode, s.target, s.radius
  FROM monsters i JOIN monster_spells s ON s.monster_id = NULLIF(i.data->>'prototype', '')::int WHERE s.monster_id <> i.id ON CONFLICT DO NOTHING;
INSERT INTO monster_equips(monster_id, item_id, slot) SELECT i.id, e.item_id, e.slot
  FROM monsters i JOIN monster_equips e ON e.monster_id = NULLIF(i.data->>'prototype', '')::int WHERE e.monster_id <> i.id ON CONFLICT DO NOTHING;

-- 3) Gardiens d'origine : la fiche du type était elle-même posée sur la carte (modifier l'un modifiait l'autre). Chacun devient un monstre
--    posé, à la même place et dans le même état ; le type reste au catalogue.
DO $$
DECLARE t RECORD; cols TEXT; nid INT; k INT;
BEGIN
  SELECT string_agg(quote_ident(column_name), ',') INTO cols FROM information_schema.columns
    WHERE table_schema = 'game_schema' AND table_name = 'monsters' AND column_name NOT IN ('id', 'name', 'data', 'level_of', 'level', 'xp_cost', 'group_id');
  FOR t IN SELECT m.id, m.name FROM monsters m WHERE m.level_of IS NULL AND NOT (m.data ? 'prototype') AND EXISTS (SELECT 1 FROM positions p WHERE p.monsters_id = m.id) LOOP
    k := 1; WHILE EXISTS (SELECT 1 FROM monsters WHERE name = t.name || ' #' || k) LOOP k := k + 1; END LOOP;
    EXECUTE format('INSERT INTO monsters(name, data, %1$s) SELECT $1, data || jsonb_build_object(''placed'', true, ''prototype'', id, ''behavior'', COALESCE(data->>''behavior'', ''passif'')), %1$s FROM monsters WHERE id = $2 RETURNING id', cols)
      INTO nid USING t.name || ' #' || k, t.id;
    INSERT INTO monster_loot(monster_id, item_id, divine_id, resource, drop_rate, qty_min, qty_max) SELECT nid, item_id, divine_id, resource, drop_rate, qty_min, qty_max FROM monster_loot WHERE monster_id = t.id;
    INSERT INTO monster_spells(monster_id, spell_id, mode, target, radius) SELECT nid, spell_id, mode, target, radius FROM monster_spells WHERE monster_id = t.id;
    INSERT INTO monster_equips(monster_id, item_id, slot) SELECT nid, item_id, slot FROM monster_equips WHERE monster_id = t.id;
    UPDATE positions SET monsters_id = nid WHERE monsters_id = t.id;
    UPDATE divine_items SET guardian_monster_id = nid WHERE guardian_monster_id = t.id;
    UPDATE monster_respawns SET monster_id = nid WHERE monster_id = t.id;
    UPDATE monster_threats SET monster_id = nid WHERE monster_id = t.id;
    UPDATE monster_buffs SET monster_id = nid WHERE monster_id = t.id;
    UPDATE monster_spell_cooldowns SET monster_id = nid WHERE monster_id = t.id;
    UPDATE shields SET target_id = nid WHERE target_kind = 'monster' AND target_id = t.id;
    UPDATE monsters SET hp_current = hp_max, energy_current = energy_max, divine_energy_current = divine_energy_max, burn_until = NULL, ai_enabled = false, ai_home_x = NULL, ai_home_y = NULL WHERE id = t.id;
  END LOOP;
END $$;
