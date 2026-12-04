SET search_path TO game_schema;
-- Usines (2026-12-04) : la récolte se fait sur la ZONE de la structure (data.production = quantité par case et par heure de chaque
-- ressource présente), dans le STOCKAGE de la structure (capacité `storage_cap`, en unités) ; le propriétaire vient la récupérer.
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS storage_cap INT NOT NULL DEFAULT 0 CHECK (storage_cap >= 0);
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS stock JSONB NOT NULL DEFAULT '{}';
