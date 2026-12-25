SET search_path TO game_schema;
-- 2026-12-05 : stock PAR CASE des ressources du terrain naturel (hors secteurs, qui ont leur propre stock). Réglé par ressource dans
-- l'admin « Ressources » : `cell_stock` = quantité disponible sur chaque case (NULL = illimité, défaut), `cell_regen_per_h` = quantité
-- regagnée par heure. `cell_stocks` ne garde que les cases déjà récoltées ; la régénération se calcule à la lecture (pas de tick).
ALTER TABLE resource_rules ADD COLUMN IF NOT EXISTS cell_stock INT, ADD COLUMN IF NOT EXISTS cell_regen_per_h INT NOT NULL DEFAULT 0;
DO $$ BEGIN ALTER TABLE resource_rules ADD CONSTRAINT chk_cell_stock CHECK ((cell_stock IS NULL OR cell_stock BETWEEN 1 AND 1000000) AND cell_regen_per_h BETWEEN 0 AND 1000000); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE IF NOT EXISTS cell_stocks (
  map_id   INT NOT NULL,
  x        INT NOT NULL,
  y        INT NOT NULL,
  resource TEXT NOT NULL,
  amount   DOUBLE PRECISION NOT NULL,   -- reste au moment `at` (fractionnaire : la régénération s'accumule)
  at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (map_id, x, y)
);
