SET search_path TO game_schema;
-- 79 : options du lot du 2026-12-09.
-- Monstre « unique à l'invocation » : une seule invocation de ce type à la fois dans tout le jeu (sur la carte ou en réserve).
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS summon_unique BOOLEAN NOT NULL DEFAULT false;
-- Énergie divine des monstres (colonnes déjà là, jamais réglées) et des invocations (copiée du type, régénérée comme la vie).
UPDATE monsters SET divine_energy_max = COALESCE(divine_energy_max, 0), divine_energy_current = COALESCE(divine_energy_current, 0)
  WHERE divine_energy_max IS NULL OR divine_energy_current IS NULL;
ALTER TABLE summons ADD COLUMN IF NOT EXISTS divine_energy_max INT NOT NULL DEFAULT 0;
ALTER TABLE summons ADD COLUMN IF NOT EXISTS divine_energy_current INT NOT NULL DEFAULT 0;
-- Sensibilité de race (en %, 100 = normale) : dégâts physiques (corps à corps, distance) et magiques (sorts) reçus, arrondis au supérieur.
ALTER TABLE races ADD COLUMN IF NOT EXISTS phys_pct  INT NOT NULL DEFAULT 100 CHECK (phys_pct  BETWEEN 0 AND 1000);
ALTER TABLE races ADD COLUMN IF NOT EXISTS magic_pct INT NOT NULL DEFAULT 100 CHECK (magic_pct BETWEEN 0 AND 1000);
-- XP donnée au propriétaire d'une structure chaque fois qu'elle est touchée.
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS xp_attacked INT NOT NULL DEFAULT 0 CHECK (xp_attacked >= 0);
-- Entretien d'un sort : énergie par heure payée par le lanceur, en plus du coût de base.
ALTER TABLE spells ADD COLUMN IF NOT EXISTS upkeep_per_h INT NOT NULL DEFAULT 0 CHECK (upkeep_per_h >= 0);
-- Un entretien en cours : jusqu'à `until` (durée des effets), sinon jusqu'à la mort du lanceur ; lié à une invocation : jusqu'à son rappel ou sa mort.
CREATE TABLE IF NOT EXISTS spell_upkeeps (
  id SERIAL PRIMARY KEY,
  caster_id INT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  spell_id  INT REFERENCES spells(id) ON DELETE CASCADE,
  per_h INT NOT NULL CHECK (per_h > 0),
  until TIMESTAMPTZ,
  summon_id INT REFERENCES summons(id) ON DELETE CASCADE);
CREATE INDEX IF NOT EXISTS spell_upkeeps_caster ON spell_upkeeps(caster_id);
