SET search_path TO game_schema;
-- Verrou d'équipement (2026-12-04) : une pièce posée sur une invocation ne se retire qu'après un délai, comme pour un personnage.
-- Délais réglés dans l'admin « Règles générales » (game_config `equip_lock_h` personnage, `summon_equip_lock_h` monstre ; défaut 12 h).
ALTER TABLE summon_items ADD COLUMN IF NOT EXISTS equipped_at TIMESTAMPTZ NOT NULL DEFAULT now();
