SET search_path TO game_schema;
-- Lot du 2026-11-29. Idempotent.
-- 1. Régénération d'une structure (comme `recovery` des monstres et des joueurs) : points de structure rendus chaque heure
--    (tick horaire), jusqu'au maximum. 0 = aucune.
-- 2. Réparation par un joueur contre des ressources : `repair` = { ressource: quantité } pour une réparation TOTALE (de 1 point
--    au maximum) ; le jeu demande une part proportionnelle aux points manquants (arrondie au supérieur). {} = pas réparable.
-- Les deux suivent le type de structure (colonnes héritables, individualisables).
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS recovery INT NOT NULL DEFAULT 0 CHECK (recovery >= 0);
ALTER TABLE buildings ADD COLUMN IF NOT EXISTS repair JSONB NOT NULL DEFAULT '{}';
