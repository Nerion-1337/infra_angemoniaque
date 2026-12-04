SET search_path TO game_schema;
-- Sorts v2 (2026-12-04) : effets précis seulement (plus de « genre », de dégâts / prix / qui peut l'apprendre sur le sort), durée
-- commune (dégâts et soin par heure + instantanés), invocation rappelée à l'échéance, plafond (nombre ou % des personnages),
-- conditions de lancer / d'utilisation, alliés par race, parchemins réservés (races, rang). Idempotente.

-- 1. Plafond (sorts, objets) et conditions (prix payé par le lanceur / l'utilisateur).
ALTER TABLE spells ADD COLUMN IF NOT EXISTS cap_mode TEXT NOT NULL DEFAULT 'none';
ALTER TABLE spells ADD COLUMN IF NOT EXISTS cap_value NUMERIC;
ALTER TABLE spells ADD COLUMN IF NOT EXISTS conditions JSONB NOT NULL DEFAULT '{}';
ALTER TABLE items ADD COLUMN IF NOT EXISTS cap_mode TEXT NOT NULL DEFAULT 'none';
ALTER TABLE items ADD COLUMN IF NOT EXISTS cap_value NUMERIC;
ALTER TABLE items ADD COLUMN IF NOT EXISTS conditions JSONB NOT NULL DEFAULT '{}';
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='chk_spell_cap') THEN
    ALTER TABLE spells ADD CONSTRAINT chk_spell_cap CHECK (cap_mode IN ('none','count','percent'));
    ALTER TABLE items ADD CONSTRAINT chk_item_cap CHECK (cap_mode IN ('none','count','percent'));
  END IF;
END $$;
-- ancien « Plafond (quantité) » des objets (jamais appliqué) → nombre de personnages détenteurs
UPDATE items SET cap_mode='count', cap_value=quantity_max WHERE cap_mode='none' AND COALESCE(quantity_max,0) > 0;

-- 2. Caractéristiques : invocations et pactes en plus (bonus du personnage).
ALTER TABLE characters ADD COLUMN IF NOT EXISTS pact_cap INT NOT NULL DEFAULT 0;

-- 3. Effets sur la durée : dégâts ET soin par heure.
ALTER TABLE spell_dots ADD COLUMN IF NOT EXISTS heal_per_h INT NOT NULL DEFAULT 0;
ALTER TABLE spell_dots DROP CONSTRAINT IF EXISTS spell_dots_damage_per_h_check;
ALTER TABLE spell_dots DROP CONSTRAINT IF EXISTS chk_spell_dots_amounts;
ALTER TABLE spell_dots ADD CONSTRAINT chk_spell_dots_amounts CHECK (damage_per_h >= 0 AND heal_per_h >= 0);

-- 4. Alliés par race (règles générales) : races alliées (elle-même comprise par défaut) et / ou membres de la même guilde.
ALTER TABLE races ADD COLUMN IF NOT EXISTS allies JSONB;
UPDATE races SET allies = jsonb_build_object('races', jsonb_build_array(key), 'guild', false) WHERE allies IS NULL;

-- 5. Parchemins : races qui peuvent l'utiliser ([] = toutes) et rang minimum ; repris de « qui peut l'apprendre » du sort.
ALTER TABLE recipes ADD COLUMN IF NOT EXISTS races JSONB NOT NULL DEFAULT '[]';
ALTER TABLE recipes ADD COLUMN IF NOT EXISTS min_rank INT;
UPDATE recipes r SET races = (SELECT COALESCE(jsonb_agg(DISTINCT CASE u WHEN 'humain' THEN 'human' WHEN 'ange' THEN 'angel' ELSE u END), '[]')
    FROM jsonb_array_elements_text(s.usable_by) u WHERE u IN ('humain','ange','demon'))
  FROM spells s WHERE r.target_kind='spell' AND s.id=r.target_id AND r.races='[]'::jsonb AND jsonb_array_length(COALESCE(s.usable_by,'[]')) > 0;

-- 6. Structures : un sort lié touche les alliés du propriétaire (`scope`) ou les autres (`others`) ; « race ou guilde » possible.
UPDATE entity_spells SET affects='scope' WHERE affects='all';
ALTER TABLE entity_spells DROP CONSTRAINT IF EXISTS chk_entity_spells_affects;
ALTER TABLE entity_spells ADD CONSTRAINT chk_entity_spells_affects CHECK (affects IN ('scope','others'));
ALTER TABLE buildings DROP CONSTRAINT IF EXISTS chk_building_scope;
ALTER TABLE buildings ADD CONSTRAINT chk_building_scope CHECK (scope IN ('race','guild','race_guild','self','all') AND scope_choices <@ ARRAY['race','guild','race_guild','self','all']);

-- 7. Sorts historiques (genre sans effets) → effets précis ; le Golem d'Éther devient un type de monstre.
INSERT INTO monsters(name, hp_max, hp_current, energy_max, energy_current, recovery, see, strength, agility, armor, locomotion)
  SELECT 'Golem d’Éther', 280, 280, 75, 75, 5, 4, 14, 8, 10, ARRAY['land'] WHERE NOT EXISTS (SELECT 1 FROM monsters WHERE name='Golem d’Éther');
UPDATE spells SET effects = jsonb_build_object('target','single','range',1,'radius',0,'affects','all',
    'summon', jsonb_build_object('kind','monster','refId',(SELECT id FROM monsters WHERE name='Golem d’Éther' ORDER BY id LIMIT 1),'qty',1))
  WHERE kind='summon' AND effects='{}'::jsonb;
UPDATE spells SET effects = '{"target":"single","range":0,"radius":0,"affects":"all","stats":[{"stat":"summon_cap","value":1}]}'::jsonb WHERE kind='summon_cap' AND effects='{}'::jsonb;
UPDATE spells SET effects = '{"target":"single","range":0,"radius":0,"affects":"all","durationH":1,"stats":[{"stat":"strength","value":4},{"stat":"agility","value":4}]}'::jsonb WHERE kind='buff' AND effects='{}'::jsonb;
UPDATE spells SET effects = jsonb_build_object('target','single','range',4,'radius',0,'affects','enemies','damage',COALESCE(damage,0)) WHERE kind='attack' AND effects='{}'::jsonb;

-- 8. Effets v1 → v2 : « soi-même » = cible unique à portée 0 ; dégâts sur la durée (dot) → dégâts par heure + durée, les dégâts
--    d'origine deviennent instantanés ; avec une durée, dégâts / soin d'origine = instantanés ; durée d'une invocation → durée du sort.
UPDATE spells SET effects = (effects - 'target') || '{"target":"single","range":0,"affects":"all"}'::jsonb WHERE effects->>'target' = 'self';
UPDATE spells SET effects = (effects - 'dot' - 'damage') || jsonb_build_object(
    'instantDamage', COALESCE((effects->>'damage')::int, 0), 'damage', (effects->'dot'->>'damage')::int,
    'durationH', GREATEST(COALESCE((effects->>'durationH')::numeric, 0), (effects->'dot'->>'hours')::numeric),
    'instantHeal', COALESCE((effects->>'heal')::int, 0), 'heal', 0)
  WHERE jsonb_typeof(effects->'dot') = 'object';
UPDATE spells SET effects = effects - 'dot' WHERE effects ? 'dot';
UPDATE spells SET effects = (effects - 'damage' - 'heal') || jsonb_build_object('instantDamage', COALESCE((effects->>'damage')::int, 0), 'instantHeal', COALESCE((effects->>'heal')::int, 0), 'damage', 0, 'heal', 0)
  WHERE COALESCE((effects->>'durationH')::numeric, 0) > 0 AND NOT effects ? 'instantDamage' AND (COALESCE((effects->>'damage')::int,0) > 0 OR COALESCE((effects->>'heal')::int,0) > 0);
UPDATE spells SET effects = jsonb_set(effects #- '{summon,durationH}', '{durationH}', to_jsonb(GREATEST(COALESCE((effects->>'durationH')::numeric,0), (effects->'summon'->>'durationH')::numeric)))
  WHERE jsonb_typeof(effects->'summon') = 'object' AND COALESCE((effects->'summon'->>'durationH')::numeric, 0) > 0;
UPDATE spells SET effects = effects #- '{summon,durationH}' WHERE jsonb_typeof(effects->'summon') = 'object' AND effects->'summon' ? 'durationH';
