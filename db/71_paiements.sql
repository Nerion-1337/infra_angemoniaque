SET search_path TO game_schema;
-- 2026-12-05 : options payantes (Stripe Checkout, paiement confirmé UNIQUEMENT par le webhook signé).
--   * cosmétiques vendus par race : avatars et blasons (image importée en admin), apparences 3D (clé du catalogue du front) ;
--   * places de personnage au-delà de races.max_per_account : prix par palier (char_slot_prices), plafond absolu (pay_settings) ;
--   * apparence 3D par défaut d'une race et d'un rang (admin Races & rangs).
-- Les avatars et logos de guilde téléversés par les joueurs sont effacés (décision du 2026-12-05) : une seule fois (migration enregistrée).
CREATE TABLE IF NOT EXISTS cosmetics (
  id          SERIAL PRIMARY KEY,
  kind        TEXT NOT NULL CHECK (kind IN ('avatar', 'crest', 'look')),
  race        TEXT,                                        -- NULL = toutes les races
  name        TEXT NOT NULL,
  image       TEXT,                                        -- avatar / blason : data URL (png, jpeg, webp)
  model       TEXT CHECK (model IS NULL OR model ~ '^[a-z0-9_]{1,40}$'),   -- apparence 3D : clé du catalogue du front
  price_cents INT NOT NULL DEFAULT 0 CHECK (price_cents BETWEEN 0 AND 1000000),   -- 0 = gratuit
  active      BOOL NOT NULL DEFAULT true,
  sort_order  INT NOT NULL DEFAULT 0,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK ((kind = 'look') = (model IS NOT NULL) AND (kind <> 'look') = (image IS NOT NULL))
);
CREATE TABLE IF NOT EXISTS cosmetic_owned (
  account_id  INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  cosmetic_id INT NOT NULL REFERENCES cosmetics(id) ON DELETE CASCADE,
  PRIMARY KEY (account_id, cosmetic_id)
);
CREATE TABLE IF NOT EXISTS guild_crests (
  guild_id    INT NOT NULL REFERENCES guilds(id) ON DELETE CASCADE,
  cosmetic_id INT NOT NULL REFERENCES cosmetics(id) ON DELETE CASCADE,
  PRIMARY KEY (guild_id, cosmetic_id)
);
ALTER TABLE accounts ADD COLUMN IF NOT EXISTS extra_slots INT NOT NULL DEFAULT 0 CHECK (extra_slots >= 0);
CREATE TABLE IF NOT EXISTS char_slot_prices (
  slot        INT PRIMARY KEY CHECK (slot BETWEEN 1 AND 1000),   -- n-ième place achetée au-delà de la limite de la race
  price_cents INT NOT NULL CHECK (price_cents BETWEEN 1 AND 1000000)
);
CREATE TABLE IF NOT EXISTS pay_settings (
  id             INT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  max_characters INT CHECK (max_characters IS NULL OR max_characters BETWEEN 0 AND 1000),   -- plafond absolu par compte, achats compris
  currency       TEXT NOT NULL DEFAULT 'eur' CHECK (currency ~ '^[a-z]{3}$')
);
INSERT INTO pay_settings(id) VALUES (1) ON CONFLICT (id) DO NOTHING;
CREATE TABLE IF NOT EXISTS payments (
  id             SERIAL PRIMARY KEY,
  account_id     INT REFERENCES accounts(id) ON DELETE SET NULL,
  kind           TEXT NOT NULL CHECK (kind IN ('cosmetic', 'slot')),
  cosmetic_id    INT REFERENCES cosmetics(id) ON DELETE SET NULL,
  character_id   INT REFERENCES characters(id) ON DELETE SET NULL,   -- avatar / apparence : appliqué à ce personnage une fois payé
  guild_id       INT REFERENCES guilds(id) ON DELETE SET NULL,       -- blason : acquis par cette guilde
  slot           INT,
  label          TEXT NOT NULL,
  amount_cents   INT NOT NULL CHECK (amount_cents > 0),
  currency       TEXT NOT NULL,
  stripe_session TEXT UNIQUE,
  status         TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'expired', 'failed')),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  paid_at        TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_payments_account ON payments(account_id, created_at DESC);
ALTER TABLE characters ADD COLUMN IF NOT EXISTS look TEXT CHECK (look IS NULL OR look ~ '^[a-z0-9_]{1,40}$');
ALTER TABLE characters ADD COLUMN IF NOT EXISTS avatar_id INT REFERENCES cosmetics(id) ON DELETE SET NULL;
ALTER TABLE guilds ADD COLUMN IF NOT EXISTS crest_id INT REFERENCES cosmetics(id) ON DELETE SET NULL;
ALTER TABLE races ADD COLUMN IF NOT EXISTS look TEXT CHECK (look IS NULL OR look ~ '^[a-z0-9_]{1,40}$');
ALTER TABLE specializations ADD COLUMN IF NOT EXISTS look TEXT CHECK (look IS NULL OR look ~ '^[a-z0-9_]{1,40}$');

UPDATE characters SET portrait = NULL WHERE portrait IS NOT NULL AND avatar_id IS NULL;
UPDATE guilds SET logo = NULL WHERE logo IS NOT NULL AND crest_id IS NULL;

-- Limite de personnages : max_per_account de la race + places achetées, bornée par le plafond absolu (admin exempté).
CREATE OR REPLACE FUNCTION chk_char_limit() RETURNS trigger AS $$
DECLARE mpa INT := 3; mt INT := NULL; cap INT; extra INT;
BEGIN
  IF (SELECT role FROM accounts WHERE id=NEW.account_id) = 'admin' THEN RETURN NEW; END IF;
  IF EXISTS (SELECT 1 FROM characters WHERE account_id=NEW.account_id AND race<>NEW.race) THEN RAISE EXCEPTION 'Même race obligatoire'; END IF;
  IF EXISTS (SELECT 1 FROM races WHERE key=NEW.race) THEN SELECT max_per_account, max_total INTO mpa, mt FROM races WHERE key=NEW.race; END IF;
  SELECT COALESCE(extra_slots, 0) INTO extra FROM accounts WHERE id=NEW.account_id;
  SELECT max_characters INTO cap FROM pay_settings WHERE id=1;
  IF mpa IS NOT NULL THEN
    mpa := mpa + COALESCE(extra, 0);
    IF cap IS NOT NULL AND mpa > cap THEN mpa := GREATEST(cap, mpa - COALESCE(extra, 0)); END IF;
    IF (SELECT count(*) FROM characters WHERE account_id=NEW.account_id) >= mpa THEN RAISE EXCEPTION '% personnages max', mpa; END IF;
  END IF;
  IF mt IS NOT NULL AND (SELECT count(*) FROM characters WHERE race=NEW.race) >= mt THEN
    RAISE EXCEPTION 'Population maximale atteinte'; END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
