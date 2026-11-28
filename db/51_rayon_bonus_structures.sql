SET search_path TO game_schema;
-- Lot du 2026-11-29. Idempotent.
-- Rayon des bonus d'une structure (`bonus_radius`, en cases) : ses bonus d'armure, d'armure magique, de vue et de portée valent pour
-- tout personnage à cette distance (Chebyshev) ; 0 = seulement l'occupant de sa case (structure occupable), comme avant.
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS bonus_radius INT NOT NULL DEFAULT 0 CHECK (bonus_radius BETWEEN 0 AND 100);
