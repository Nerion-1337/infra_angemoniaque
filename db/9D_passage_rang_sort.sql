SET search_path TO game_schema;
-- 9D : passage de rang, condition « sort lancé juste avant ». Idempotent.
-- Dernier sort lancé par le personnage lui-même (pas par sa monture ni par une créature contrôlée) ; remis à NULL quand il a servi à un passage.
-- Les autres nouvelles conditions (rang précédent exigé, objets à posséder) vivent dans `specializations.requirements` (JSONB, champs absents = défaut).
ALTER TABLE characters ADD COLUMN IF NOT EXISTS last_spell_id INT REFERENCES spells(id) ON DELETE SET NULL;
ALTER TABLE characters ADD COLUMN IF NOT EXISTS last_spell_at TIMESTAMPTZ;
