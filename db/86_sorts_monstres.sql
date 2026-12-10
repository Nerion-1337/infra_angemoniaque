SET search_path TO game_schema;
-- 86 : les monstres lancent leurs sorts actifs (IA à règles et IA apprise, back src/game/monsterSpells.ts).
-- Délai avant de relancer, par monstre (spells.cooldown_h, comme spell_cooldowns pour les personnages).
CREATE TABLE IF NOT EXISTS monster_spell_cooldowns (
  monster_id INT NOT NULL REFERENCES monsters(id) ON DELETE CASCADE,
  spell_id   INT NOT NULL REFERENCES spells(id) ON DELETE CASCADE,
  ready_at   TIMESTAMPTZ NOT NULL,
  PRIMARY KEY (monster_id, spell_id));
-- Caractéristique d'un monstre modifiée pour une durée (sort à durée : + force…) : rétablie au tick à l'échéance.
CREATE TABLE IF NOT EXISTS monster_buffs (
  id SERIAL PRIMARY KEY,
  monster_id INT NOT NULL REFERENCES monsters(id) ON DELETE CASCADE,
  stat TEXT NOT NULL, delta INT NOT NULL, source TEXT, expires_at TIMESTAMPTZ NOT NULL);
CREATE INDEX IF NOT EXISTS monster_buffs_exp ON monster_buffs(expires_at);

-- Deux sorts de monstre (réglables en admin) : dégâts de zone (portée 3, une fois par 24 h) et regain (PV, énergie, force ; une fois par 96 h).
INSERT INTO spells(name, energy_cost, description, effects, cooldown_h, shop)
SELECT 'Onde de choc', 10, 'Sort de monstre : dégâts magiques sur la case visée et ses voisines, jusqu''à 3 cases. Une fois par 24 h.',
  '{"target":"area","range":3,"radius":1,"affects":"enemies","damage":30}'::jsonb, 24, false
WHERE NOT EXISTS (SELECT 1 FROM spells WHERE name = 'Onde de choc');
INSERT INTO spells(name, energy_cost, description, effects, cooldown_h, shop)
SELECT 'Second souffle', 0, 'Sort de monstre : regain de vie et d''énergie, force accrue pendant 3 h. Une fois par 96 h.',
  '{"target":"single","range":0,"durationH":3,"stats":[{"stat":"hp","value":80},{"stat":"energy","value":40},{"stat":"strength","value":5}]}'::jsonb, 96, false
WHERE NOT EXISTS (SELECT 1 FROM spells WHERE name = 'Second souffle');
-- Liés en ACTIF à tous les types de monstres (pas aux monstres posés : ils suivent leur type), sauf ceux qu'un sort d'invocation fait apparaître
-- (sinon un joueur qui contrôle son invocation les aurait).
INSERT INTO monster_spells(monster_id, spell_id, mode)
SELECT m.id, s.id, 'active' FROM monsters m CROSS JOIN spells s
WHERE s.name IN ('Onde de choc', 'Second souffle') AND m.level_of IS NULL AND NULLIF(m.data->>'prototype', '') IS NULL
  AND m.id NOT IN (SELECT (effects->'summon'->>'refId')::int FROM spells WHERE effects->'summon'->>'kind' = 'monster' AND effects->'summon'->>'refId' ~ '^[0-9]+$')
ON CONFLICT DO NOTHING;
