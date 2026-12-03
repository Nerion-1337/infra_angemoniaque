SET search_path TO game_schema;
-- Lot du 2026-12-02. Idempotent.
-- Invocation rappelée : elle quitte la carte (plus de position) mais garde sa ligne (vie, énergie, caractéristiques, sorts) ;
-- `recalled_at` non NULL = en réserve. Le tick continue de la régénérer : elle revient avec sa vie et son énergie + la
-- régénération des heures écoulées. Elle compte toujours dans la limite d'invocations.
ALTER TABLE summons ADD COLUMN IF NOT EXISTS recalled_at TIMESTAMPTZ;
-- Sorts individuels d'une invocation (admin), en plus de ceux de son type (monster_spells).
CREATE TABLE IF NOT EXISTS summon_spells (
  summon_id INT NOT NULL REFERENCES summons(id) ON DELETE CASCADE,
  spell_id  INT NOT NULL REFERENCES spells(id) ON DELETE CASCADE,
  mode      TEXT NOT NULL DEFAULT 'active' CHECK (mode IN ('active', 'passive')),
  PRIMARY KEY (summon_id, spell_id)
);
-- Règle générale « map_players » (game_config) : races qui voient la position des autres joueurs sur leur carte du monde.
INSERT INTO game_config(key, value) VALUES ('map_players', '[]') ON CONFLICT (key) DO NOTHING;
