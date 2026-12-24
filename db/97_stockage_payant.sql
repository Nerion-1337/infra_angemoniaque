SET search_path TO game_schema;
-- 2026-12-24 : places payantes (Stripe) du sac à dos et des coffres, en plus des places gratuites (or du jeu, parchemins).
--   * storage_offers : une offre par réserve (sac, coffre de capitale de race, coffre de capitale de guilde), réglée en admin
--     Boutique : prix d'un achat, places ajoutées par achat, nombre d'achats maximum par personnage, active ;
--   * characters.*_paid_slots / *_paid_buys : places payées et nombre d'achats, par personnage. Ces places s'AJOUTENT à la taille
--     gratuite (bag_size, chest_size, guild_chest_size) et ne comptent jamais dans les limites de la capitale (chestMax) ni du
--     parchemin d'agrandissement. Celles du coffre de guilde valent pour toute capitale de guilde et survivent à sa destruction ;
--   * payments.kind 'storage' (+ storage_kind ; payments.slot = places ajoutées par cet achat).
-- Idempotente.
CREATE TABLE IF NOT EXISTS storage_offers (
  kind        TEXT PRIMARY KEY CHECK (kind IN ('bag', 'chest', 'guild_chest')),
  price_cents INT NOT NULL CHECK (price_cents BETWEEN 1 AND 1000000),
  slots       INT NOT NULL CHECK (slots BETWEEN 1 AND 1000),
  max_buys    INT NOT NULL CHECK (max_buys BETWEEN 0 AND 1000),   -- 0 = rien à vendre
  active      BOOLEAN NOT NULL DEFAULT true
);
INSERT INTO storage_offers(kind, price_cents, slots, max_buys) VALUES ('bag', 199, 5, 4), ('chest', 199, 5, 4), ('guild_chest', 299, 5, 4)
  ON CONFLICT (kind) DO NOTHING;
ALTER TABLE characters ADD COLUMN IF NOT EXISTS bag_paid_slots INT NOT NULL DEFAULT 0 CHECK (bag_paid_slots >= 0);
ALTER TABLE characters ADD COLUMN IF NOT EXISTS bag_paid_buys INT NOT NULL DEFAULT 0 CHECK (bag_paid_buys >= 0);
ALTER TABLE characters ADD COLUMN IF NOT EXISTS chest_paid_slots INT NOT NULL DEFAULT 0 CHECK (chest_paid_slots >= 0);
ALTER TABLE characters ADD COLUMN IF NOT EXISTS chest_paid_buys INT NOT NULL DEFAULT 0 CHECK (chest_paid_buys >= 0);
ALTER TABLE characters ADD COLUMN IF NOT EXISTS guild_chest_paid_slots INT NOT NULL DEFAULT 0 CHECK (guild_chest_paid_slots >= 0);
ALTER TABLE characters ADD COLUMN IF NOT EXISTS guild_chest_paid_buys INT NOT NULL DEFAULT 0 CHECK (guild_chest_paid_buys >= 0);
ALTER TABLE payments ADD COLUMN IF NOT EXISTS storage_kind TEXT CHECK (storage_kind IS NULL OR storage_kind IN ('bag', 'chest', 'guild_chest'));
ALTER TABLE payments DROP CONSTRAINT IF EXISTS payments_kind_check;
ALTER TABLE payments ADD CONSTRAINT payments_kind_check CHECK (kind IN ('cosmetic', 'slot', 'storage'));
