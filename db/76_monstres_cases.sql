SET search_path TO game_schema;
-- 76 : un monstre au sol subit les cases comme un joueur (brûlure du volcan, sorts passifs de case) ; un TYPE peut en être
-- immunisé (ex. Balrog de feu) : ses monstres posés / apparus suivent leur type. Les monstres volants passent au-dessus.
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ground_immune BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS burn_until TIMESTAMPTZ;
