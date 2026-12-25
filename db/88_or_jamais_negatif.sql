SET search_path TO game_schema;
-- 88 : or et réserves jamais négatifs (audit de sécurité, double dépense). Deux achats simultanés passaient tous deux le test
-- « or suffisant » puis déduisaient. Le back verrouille désormais le personnage (ownChar : FOR UPDATE) ; la base refuse en plus
-- tout solde négatif (filet de sécurité : une requête qui l'enfreindrait échoue au lieu de créer de l'or).
UPDATE characters SET gold = 0 WHERE gold < 0;
ALTER TABLE characters DROP CONSTRAINT IF EXISTS characters_gold_nonneg;
ALTER TABLE characters ADD CONSTRAINT characters_gold_nonneg CHECK (gold >= 0);
UPDATE items SET shop_stock = 0 WHERE shop_stock < 0;
ALTER TABLE items DROP CONSTRAINT IF EXISTS items_shop_stock_nonneg;
ALTER TABLE items ADD CONSTRAINT items_shop_stock_nonneg CHECK (shop_stock IS NULL OR shop_stock >= 0);
