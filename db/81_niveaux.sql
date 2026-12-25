SET search_path TO game_schema;
-- 81 : niveaux des objets, sorts, structures et monstres.
-- Un niveau = une copie cachée de l'élément (toutes ses caractéristiques, éditées comme lui) : `level_of` = l'élément de base (niveau 1),
-- `level` = son numéro, `xp_cost` = XP du joueur pour passer à ce niveau depuis le précédent.
-- Monter de niveau : objet du sac / sort appris / structure du joueur → remplacés par la copie du niveau suivant ;
-- invocation → ses caractéristiques gagnent l'écart entre les deux niveaux de son type (`summons.level`).
ALTER TABLE items     ADD COLUMN IF NOT EXISTS level_of INT REFERENCES items(id) ON DELETE CASCADE;
ALTER TABLE spells    ADD COLUMN IF NOT EXISTS level_of INT REFERENCES spells(id) ON DELETE CASCADE;
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS level_of INT REFERENCES buildings(id) ON DELETE CASCADE;
ALTER TABLE monsters  ADD COLUMN IF NOT EXISTS level_of INT REFERENCES monsters(id) ON DELETE CASCADE;
ALTER TABLE items     ADD COLUMN IF NOT EXISTS level INT NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 100);
ALTER TABLE spells    ADD COLUMN IF NOT EXISTS level INT NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 100);
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS level INT NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 100);
ALTER TABLE monsters  ADD COLUMN IF NOT EXISTS level INT NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 100);
ALTER TABLE items     ADD COLUMN IF NOT EXISTS xp_cost INT NOT NULL DEFAULT 0 CHECK (xp_cost >= 0);
ALTER TABLE spells    ADD COLUMN IF NOT EXISTS xp_cost INT NOT NULL DEFAULT 0 CHECK (xp_cost >= 0);
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS xp_cost INT NOT NULL DEFAULT 0 CHECK (xp_cost >= 0);
ALTER TABLE monsters  ADD COLUMN IF NOT EXISTS xp_cost INT NOT NULL DEFAULT 0 CHECK (xp_cost >= 0);
CREATE UNIQUE INDEX IF NOT EXISTS items_level_uq     ON items(level_of, level)     WHERE level_of IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS spells_level_uq    ON spells(level_of, level)    WHERE level_of IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS buildings_level_uq ON buildings(level_of, level) WHERE level_of IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS monsters_level_uq  ON monsters(level_of, level)  WHERE level_of IS NOT NULL;
ALTER TABLE summons ADD COLUMN IF NOT EXISTS level INT NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 100);
