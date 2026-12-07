SET search_path TO game_schema;
-- 74 : comportement des monstres (partie 1, règles sans apprentissage).
-- Zones comptées en cases (8 directions) autour du POINT D'ATTACHE du monstre (sa case de départ) :
--   aggro  : tout personnage qui y entre est attaqué ;
--   combat : un personnage qui l'a attaqué y est poursuivi ;
--   fuite  : sous ai_flee_hp % de vie, il fuit sans sortir de cette zone.
-- Réglage par TYPE (NULL = valeur générale game_config.monster_ai) ; les monstres posés / apparus suivent leur type.
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_aggro   INT CHECK (ai_aggro   BETWEEN 0 AND 50);
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_combat  INT CHECK (ai_combat  BETWEEN 0 AND 50);
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_flee    INT CHECK (ai_flee    BETWEEN 0 AND 50);
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_flee_hp INT CHECK (ai_flee_hp BETWEEN 0 AND 100);
-- Point d'attache (posé au premier passage, effacé quand l'admin déplace le monstre).
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_home_x INT;
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_home_y INT;
-- Qui a attaqué quel monstre : effacé dès que l'attaquant quitte la zone de combat (ou la carte).
CREATE TABLE IF NOT EXISTS monster_threats (
  monster_id   INT NOT NULL REFERENCES monsters(id) ON DELETE CASCADE,
  character_id INT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (monster_id, character_id));
-- Valeurs générales : désactivé par défaut (l'admin l'active), un pas toutes les 10 s.
INSERT INTO game_config(key, value) VALUES ('monster_ai', '{"enabled":false,"intervalS":10,"aggro":3,"combat":6,"flee":8,"fleeHp":20}')
  ON CONFLICT (key) DO NOTHING;
