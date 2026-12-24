SET search_path TO game_schema;
-- 99 : l'énergie d'une téléportation est le « Coût en énergie » du sort (spells.energy_cost) ; worldTeleport.energy ne reste que si les deux options sont là.
-- Convertit les sorts créés avec la 98 en gardant leur coût total. Rejouable : les clés converties disparaissent.
UPDATE spells SET energy_cost = COALESCE(energy_cost, 0) + (effects->'teleport'->>'maxEnergy')::int,
    effects = CASE WHEN jsonb_typeof(effects->'worldTeleport') = 'object'
      THEN jsonb_set(effects #- '{teleport,maxEnergy}', '{worldTeleport,energy}', to_jsonb(COALESCE((effects->'worldTeleport'->>'energy')::int, 0) + COALESCE(energy_cost, 0)))
      ELSE effects #- '{teleport,maxEnergy}' END
  WHERE effects->'teleport' ? 'maxEnergy';
UPDATE spells SET energy_cost = COALESCE(energy_cost, 0) + (effects->'worldTeleport'->>'energy')::int, effects = effects #- '{worldTeleport,energy}'
  WHERE effects->'worldTeleport' ? 'energy' AND COALESCE(jsonb_typeof(effects->'teleport'), 'null') = 'null';
