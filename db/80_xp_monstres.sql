SET search_path TO game_schema;
-- 80 : expérience des monstres invoqués (réglée par type).
-- Le type « gagne de l'XP » : XP par heure, par coup à mains nues ; armes, sorts, coups sur un monstre / une structure / un joueur
-- rapportent la même XP qu'à un personnage. Le propriétaire dépense cette XP pour améliorer l'invocation (mêmes paliers que les personnages).
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS xp_enabled BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS xp_per_h   INT NOT NULL DEFAULT 0 CHECK (xp_per_h >= 0);
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS xp_unarmed INT NOT NULL DEFAULT 0 CHECK (xp_unarmed >= 0);
-- Gardée à la mort : la prochaine invocation de ce type par le même joueur reprend son XP et ses améliorations (sinon repart de 0).
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS xp_keep BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE summons ADD COLUMN IF NOT EXISTS xp BIGINT NOT NULL DEFAULT 0;
ALTER TABLE summons ADD COLUMN IF NOT EXISTS upgrades JSONB NOT NULL DEFAULT '{}';
CREATE TABLE IF NOT EXISTS summon_progress (
  owner_id   INT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  monster_id INT NOT NULL REFERENCES monsters(id) ON DELETE CASCADE,
  xp BIGINT NOT NULL DEFAULT 0, upgrades JSONB NOT NULL DEFAULT '{}',
  PRIMARY KEY (owner_id, monster_id));
