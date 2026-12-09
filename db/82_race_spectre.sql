SET search_path TO game_schema;
-- 82 : race Spectre, transformation des humains (pas choisissable à la création) ; reçoit 50 % des dégâts physiques, 150 % des dégâts magiques.
-- Reprend les caractéristiques de base, la zone d'apparition et les rangs des humains (modifiables ensuite en admin « Races & Rangs »).
INSERT INTO races (key, name, base_stats, color, active, selectable, access, phys_pct, magic_pct, spawn_map_id, spawn_x, spawn_y, spawn_radius)
  SELECT 'spectre', 'Spectre', h.base_stats, '#9fb4c8', true, false, '{"groups":[{"races":["human"]}]}'::jsonb, 50, 150, h.spawn_map_id, h.spawn_x, h.spawn_y, h.spawn_radius
  FROM races h WHERE h.key = 'human'
  ON CONFLICT (key) DO NOTHING;
DO $$ DECLARE cols TEXT; BEGIN
  IF NOT EXISTS (SELECT 1 FROM specializations WHERE race = 'spectre') THEN
    SELECT string_agg(quote_ident(column_name), ',' ORDER BY ordinal_position) INTO cols FROM information_schema.columns
      WHERE table_schema = 'game_schema' AND table_name = 'specializations' AND column_name NOT IN ('id', 'race');
    EXECUTE format('INSERT INTO specializations(race,%s) SELECT %L,%s FROM specializations WHERE race = %L ORDER BY current_rank', cols, 'spectre', cols, 'human');
  END IF;
END $$;
