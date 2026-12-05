SET search_path TO game_schema;
-- Icône d'une structure (admin Structures › Apparence), comme monsters.icon : clé de la bibliothèque d'icônes du front,
-- NULL = celle du design 3D (`model`), sinon selon le type de construction. Héritée du type comme `model`. Idempotente.
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS icon TEXT;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='chk_building_icon') THEN
    ALTER TABLE buildings ADD CONSTRAINT chk_building_icon CHECK (icon IS NULL OR icon ~ '^[a-z0-9_]{1,40}$');
  END IF;
END $$;
