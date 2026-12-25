SET search_path TO game_schema;
-- 92 : tutoriel guidé du jeu, suivi par compte (et non plus par navigateur) : NULL = à montrer à la première entrée en jeu.
-- Comptes qui ont déjà un personnage : ils connaissent le jeu, tutoriel considéré vu. Comptes sans personnage : ils le verront.
ALTER TABLE accounts ADD COLUMN IF NOT EXISTS tutorial_done_at TIMESTAMPTZ;
UPDATE accounts a SET tutorial_done_at = now() WHERE tutorial_done_at IS NULL AND EXISTS (SELECT 1 FROM characters c WHERE c.account_id = a.id);
