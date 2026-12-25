SET search_path TO game_schema;
-- 84 : apparences 3D du Spectre (catalogue du front lib/heroLooks.js) : soldat spectral (race, rangs 1-2), la Faucheuse (rangs 3-4),
-- la Mort (rang 5, divin). Seulement si rien n'a été choisi en admin.
UPDATE races SET look = 'spectre' WHERE key = 'spectre' AND look IS NULL;
UPDATE specializations SET look = CASE WHEN current_rank >= 5 THEN 'spectre_death' WHEN current_rank >= 3 THEN 'spectre_reaper' ELSE 'spectre' END
  WHERE race = 'spectre' AND look IS NULL;
