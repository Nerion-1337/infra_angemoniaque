SET search_path TO game_schema;
-- 2026-12-04 : modes d'attaque par type de monstre (corps à corps, distance, sort), dans les deux sens : le monstre, l'invocation de
-- ce type et le cavalier de cette monture ne peuvent ni attaquer ni être attaqués d'un mode à faux. {} = tout permis. Idempotente.
-- (structures : buildings.occupant_attack, désormais lui aussi dans les deux sens pour l'occupant de la case.)
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS attack_modes JSONB NOT NULL DEFAULT '{}';
-- Forum : personnage choisi pour écrire (sujet et message) ; par défaut, le dernier personnage joué du compte.
ALTER TABLE accounts ADD COLUMN IF NOT EXISTS last_character_id INT REFERENCES characters(id) ON DELETE SET NULL;
ALTER TABLE forum_topics ADD COLUMN IF NOT EXISTS character_id INT REFERENCES characters(id) ON DELETE SET NULL;
ALTER TABLE forum_posts ADD COLUMN IF NOT EXISTS character_id INT REFERENCES characters(id) ON DELETE SET NULL;
