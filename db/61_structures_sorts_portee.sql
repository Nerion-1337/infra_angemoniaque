SET search_path TO game_schema;
-- Structures (2026-12-04) : tout effet passe par des sorts liés ; portée choisie par le propriétaire ; armure magique ; rareté ;
-- capitale de race et portails reliés ; coût en énergie des objets ; équipement propre aux invocations ; objets au sol. Idempotente.

-- 1. Structure : armure magique, rareté, portée (bénéficiaires) et choix laissés au propriétaire, portail relié.
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS magic_armor INT NOT NULL DEFAULT 0;
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS rarity TEXT NOT NULL DEFAULT 'commun';
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS scope TEXT NOT NULL DEFAULT 'race';
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS scope_choices TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS portal_to INT REFERENCES buildings(id) ON DELETE SET NULL;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='chk_building_rarity') THEN
    ALTER TABLE buildings ADD CONSTRAINT chk_building_rarity CHECK (rarity IN ('commun','rare','epique','legendaire','divin'));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='chk_building_scope') THEN
    ALTER TABLE buildings ADD CONSTRAINT chk_building_scope CHECK (scope IN ('race','self','guild','all') AND scope_choices <@ ARRAY['race','self','guild','all']);
  END IF;
END $$;

-- 2. Sort lié à une structure : qui il touche dans la zone — la portée du propriétaire (`scope`), les autres (`others`), tous (`all`).
ALTER TABLE entity_spells ADD COLUMN IF NOT EXISTS affects TEXT NOT NULL DEFAULT 'scope';
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='chk_entity_spells_affects') THEN
    ALTER TABLE entity_spells ADD CONSTRAINT chk_entity_spells_affects CHECK (affects IN ('scope','others','all'));
  END IF;
END $$;

-- 3. Bonus généraux des structures (armure, armure magique, vue, portée) → sort continu « Aura : <nom> » lié à la structure
--    (bénéficiaires = sa portée), puis remis à 0 : ils ne servent plus. Une structure posée d'un type garde ses bonus individuels.
DO $$ DECLARE b RECORD; sid INT; st JSONB; BEGIN
  -- structures posées qui suivent les bonus de leur type : rien à créer (elles héritent du sort du type, SPELLS_OF)
  FOR b IN SELECT * FROM buildings WHERE (COALESCE(bonus_armor,0) <> 0 OR COALESCE(bonus_magic_armor,0) <> 0 OR COALESCE(bonus_see,0) <> 0 OR COALESCE(bonus_range,0) <> 0)
      AND NOT (type_id IS NOT NULL AND NOT (COALESCE(overrides,'{}') && ARRAY['bonus_armor','bonus_magic_armor','bonus_see','bonus_range'])) ORDER BY is_type DESC, id LOOP
    -- structure posée aux bonus individuels sans sorts propres : elle garde d'abord ceux de son type (ses sorts propres les remplacent)
    IF b.type_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM entity_spells WHERE kind='building' AND ref_id=b.id) THEN
      INSERT INTO entity_spells(kind, ref_id, spell_id, mode, affects) SELECT 'building', b.id, es.spell_id, es.mode, es.affects FROM entity_spells es JOIN spells sp ON sp.id=es.spell_id
        WHERE es.kind='building' AND es.ref_id=b.type_id AND sp.description IS DISTINCT FROM 'Bonus de la structure (repris des anciens bonus généraux)' ON CONFLICT DO NOTHING;   -- sauf l'aura du type : la sienne la remplace
    END IF;
    st := '[]'::jsonb;
    IF COALESCE(b.bonus_armor,0) <> 0 THEN st := st || jsonb_build_array(jsonb_build_object('stat','armor','value',b.bonus_armor)); END IF;
    IF COALESCE(b.bonus_magic_armor,0) <> 0 THEN st := st || jsonb_build_array(jsonb_build_object('stat','magic_armor','value',b.bonus_magic_armor)); END IF;
    IF COALESCE(b.bonus_see,0) <> 0 THEN st := st || jsonb_build_array(jsonb_build_object('stat','see','value',b.bonus_see)); END IF;
    IF COALESCE(b.bonus_range,0) <> 0 THEN st := st || jsonb_build_array(jsonb_build_object('stat','range','value',b.bonus_range)); END IF;
    INSERT INTO spells(name, kind, energy_cost, price, shop, usable_by, effects, description)
      VALUES ('Aura : ' || COALESCE(b.name, 'structure n°' || b.id), 'buff', 0, 0, false, '["structure"]',
        jsonb_build_object('target','area','radius',GREATEST(COALESCE(b.bonus_radius,0),0),'affects','all','stats',st),
        'Bonus de la structure (repris des anciens bonus généraux)') RETURNING id INTO sid;
    INSERT INTO entity_spells(kind, ref_id, spell_id, mode, affects) VALUES ('building', b.id, sid, 'passive', 'all') ON CONFLICT DO NOTHING;
  END LOOP;
  UPDATE buildings SET bonus_armor=0, bonus_magic_armor=0, bonus_see=0, bonus_range=0 WHERE bonus_armor<>0 OR bonus_magic_armor<>0 OR bonus_see<>0 OR bonus_range<>0;
END $$;

-- 4. Capitales de race : genre `capital` ; leur race reste dans data.race. Le genre des autres structures suit leur design (front).

-- 5. Objet : coût en énergie de son utilisation ; arme : remplace le coût d'attaque par défaut. NULL = coût par défaut.
ALTER TABLE items ADD COLUMN IF NOT EXISTS energy_cost INT CHECK (energy_cost IS NULL OR energy_cost BETWEEN 0 AND 1000);

-- 6. Équipement propre à une invocation (pris dans le sac de son propriétaire), sur les parties équipables de son type.
CREATE TABLE IF NOT EXISTS summon_items (
  summon_id INT NOT NULL REFERENCES summons(id) ON DELETE CASCADE,
  item_id INT NOT NULL REFERENCES items(id),
  slot TEXT NOT NULL,
  PRIMARY KEY (summon_id, slot));

-- 7. Objets au sol (positions.item_id) : à la mort d'une invocation, son équipement tombe sur sa case ; ramassable par tous.
CREATE INDEX IF NOT EXISTS idx_pos_ground ON positions(map_id, coord_x, coord_y) WHERE item_id IS NOT NULL;
