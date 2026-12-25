SET search_path TO game_schema;
-- 77 : l'IA s'attribue à chaque monstre posé (case « IA » de l'onglet « Sur les cartes ») au lieu d'un interrupteur général.
-- Point d'ancrage (ai_home_x/y, migration 74) : centre des zones, et case de réapparition quand le monstre réapparaît.
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_enabled BOOLEAN NOT NULL DEFAULT false;
UPDATE game_config SET value = value - 'enabled' WHERE key = 'monster_ai';
-- Monstres déjà posés : ancrage = case actuelle.
UPDATE monsters m SET ai_home_x = p.coord_x, ai_home_y = p.coord_y FROM positions p WHERE p.monsters_id = m.id AND m.ai_home_x IS NULL;
