SET search_path TO game_schema;
-- 2026-12-04 : coffre de la capitale de guilde DISTINCT de celui de la capitale de race (même personnage, deux coffres) ;
-- marché de la capitale de guilde : une annonce ouverte à toute la race (guild_id NULL) ou réservée à la guilde du vendeur.
-- Idempotente.
ALTER TABLE characters ADD COLUMN IF NOT EXISTS guild_chest_size INT NOT NULL DEFAULT 10;
ALTER TABLE characters ADD COLUMN IF NOT EXISTS guild_chest_gold BIGINT NOT NULL DEFAULT 0 CHECK (guild_chest_gold >= 0);
ALTER TABLE characters ADD COLUMN IF NOT EXISTS guild_chest_resources JSONB NOT NULL DEFAULT '{}';
-- objet rangé dans un coffre (in_chest) : lequel ('race' = capitale de race, 'guild' = capitale de guilde)
ALTER TABLE character_items ADD COLUMN IF NOT EXISTS chest_kind TEXT NOT NULL DEFAULT 'race' CHECK (chest_kind IN ('race', 'guild'));
ALTER TABLE market_listings ADD COLUMN IF NOT EXISTS guild_id INT REFERENCES guilds(id) ON DELETE CASCADE;
