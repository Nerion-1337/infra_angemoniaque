SET search_path TO game_schema;
-- 9I (2026-12-30) : « Alliés et ennemis » supprimé des règles générales ; la grille « Races qui peuvent s'attaquer » (game_config.race_pvp) fait foi. Idempotente.
ALTER TABLE races DROP COLUMN IF EXISTS allies;
