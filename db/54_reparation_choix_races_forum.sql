SET search_path TO game_schema;
-- Lot du 2026-12-02. Idempotent.
-- 1. Réparation des structures : plusieurs combinaisons au choix. `buildings.repair` devient un TABLEAU d'objets
--    { ressource: quantité d'une réparation totale } ; l'ancien objet unique (migration 53) devient la 1re combinaison.
-- 2. Races : `selectable` = proposée à la création d'un personnage (défaut : oui) ; `access` = combinaisons au choix
--    (mêmes conditions que l'activation des structures + race actuelle + XP totale) pour qu'un personnage ÉVOLUE vers
--    cette race. Défaut : aucune combinaison (pas d'évolution vers elle).
-- 3. Forum : `races_hidden` = une catégorie réservée à certaines races est invisible (ni listée, ni ouvrable) pour les autres.
UPDATE buildings SET repair = CASE WHEN repair = '{}'::jsonb THEN '[]'::jsonb ELSE jsonb_build_array(repair) END WHERE jsonb_typeof(repair) = 'object';
ALTER TABLE buildings ALTER COLUMN repair SET DEFAULT '[]';
ALTER TABLE races ADD COLUMN IF NOT EXISTS selectable BOOLEAN NOT NULL DEFAULT true;
ALTER TABLE races ADD COLUMN IF NOT EXISTS access JSONB NOT NULL DEFAULT '{"groups":[]}';
ALTER TABLE forum_categories ADD COLUMN IF NOT EXISTS races_hidden BOOLEAN NOT NULL DEFAULT false;
