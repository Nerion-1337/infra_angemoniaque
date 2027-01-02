SET search_path TO game_schema;
-- 9R (2027-01-02) : places d'un rang en % d'une ou plusieurs races. Idempotent.
-- `max_population_races` : clés des races dont la population sert de base à `max_population_percent` ; NULL = tous les personnages.
-- Sans effet si `max_population_count` (quantité fixe) est renseigné.
ALTER TABLE specializations ADD COLUMN IF NOT EXISTS max_population_races TEXT[] CHECK (cardinality(max_population_races) > 0);
