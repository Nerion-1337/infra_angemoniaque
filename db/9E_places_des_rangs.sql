SET search_path TO game_schema;
-- 9E : places d'un rang. Idempotent.
-- `max_population_count` : nombre fixe de personnages admis à ce rang ; NULL = `max_population_percent` (% de tous les personnages).
ALTER TABLE specializations ADD COLUMN IF NOT EXISTS max_population_count INT CHECK (max_population_count >= 0);
-- `positions.map_since` : depuis quand l'occupant est sur ce monde (posé à chaque changement de monde, quelle qu'en soit la cause) :
-- rang complet → c'est le détenteur présent au Monde des Morts depuis le plus longtemps qui cède sa place.
ALTER TABLE positions ADD COLUMN IF NOT EXISTS map_since TIMESTAMPTZ NOT NULL DEFAULT now();
CREATE OR REPLACE FUNCTION trg_pos_map_since() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.map_id IS DISTINCT FROM OLD.map_id THEN NEW.map_since := now(); END IF;
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS pos_map_since ON positions;
CREATE TRIGGER pos_map_since BEFORE UPDATE OF map_id ON positions FOR EACH ROW EXECUTE FUNCTION trg_pos_map_since();
