SET search_path TO game_schema;
-- 9K (2026-12-30) : prix de l'équipement et usure des outils. Jouée une seule fois (les prix sont multipliés).
--  - objets réservés aux Humains : prix × 2 ; aux Anges ou aux Démons : prix × 3 (parchemins et outils non concernés) ;
--  - outils de récolte : 20 or, durabilité 50 = 50 récoltes avant de se briser (réglable dans Admin › Objets) ;
--  - `uses_left` : utilisations restantes de l'exemplaire (NULL = neuf) ; sur une pile, celles de la pièce en service. Suivi au marché.
ALTER TABLE character_items ADD COLUMN IF NOT EXISTS uses_left INT CHECK (uses_left IS NULL OR uses_left > 0);
ALTER TABLE market_listings ADD COLUMN IF NOT EXISTS uses_left INT CHECK (uses_left IS NULL OR uses_left > 0);
UPDATE items SET price = price * CASE WHEN usable_by = '["human"]'::jsonb THEN 2 ELSE 3 END
  WHERE usable_by IN ('["human"]'::jsonb, '["angel"]'::jsonb, '["demon"]'::jsonb) AND slot IS DISTINCT FROM 'scroll' AND slot IS DISTINCT FROM 'tool' AND price > 0;
UPDATE items SET price = 20, durability = COALESCE(NULLIF(durability, 0), 50) WHERE slot = 'tool';
