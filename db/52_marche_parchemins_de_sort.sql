SET search_path TO game_schema;
-- Lot du 2026-11-29 (2). Idempotent (gardé par la colonne market_listings.res_key).
-- Un sort s'apprend : il ne se vend plus, ni au marché ni en boutique. On vend son PARCHEMIN (objet), qui l'apprend à l'usage.
-- 1. Marché : annonces d'objets (parchemins compris) et de RESSOURCES (`res_key`, `qty`) ; les annonces de sorts non vendues
--    sont annulées et le sort rendu au vendeur.
-- 2. Boutique : chaque sort encore « en boutique » devient un parchemin de sort au même prix (mêmes races, réserve 999), avec sa
--    recette (aucune ressource, parchemin consommé) ; le sort sort de la boutique.
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='game_schema' AND table_name='market_listings' AND column_name='res_key') THEN RETURN; END IF;
  ALTER TABLE market_listings ADD COLUMN res_key TEXT, ADD COLUMN qty INT NOT NULL DEFAULT 1 CHECK (qty >= 1);
  INSERT INTO character_spells(character_id, spell_id) SELECT DISTINCT l.seller_id, l.ref_id FROM market_listings l
    WHERE l.kind='spell' AND NOT l.sold AND l.seller_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM character_spells cs WHERE cs.character_id=l.seller_id AND cs.spell_id=l.ref_id);
  DELETE FROM market_listings WHERE kind='spell' AND NOT sold;
  INSERT INTO items(name, slot, rarity, quantity_max, price, shop, shop_stock, shop_races, data)
    SELECT 'Parchemin : ' || s.name, 'scroll', COALESCE(s.rarity, 'commun'), 9999, COALESCE(s.price, 0), true, 999, s.shop_races, jsonb_build_object('kind', 'spell_scroll', 'spell_id', s.id)
    FROM spells s WHERE s.shop AND NOT EXISTS (SELECT 1 FROM recipes r WHERE r.target_kind='spell' AND r.target_id=s.id);
  INSERT INTO recipes(scroll_item_id, target_kind, target_id, qty_out, resources, consume_scroll)
    SELECT i.id, 'spell', (i.data->>'spell_id')::int, 1, '{}', true FROM items i
    WHERE i.data->>'kind'='spell_scroll' AND NOT EXISTS (SELECT 1 FROM recipes r WHERE r.scroll_item_id=i.id);
  UPDATE spells SET shop=false WHERE shop;
END $$;
