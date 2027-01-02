SET search_path TO game_schema;
-- 9M (2027-01-02) : achats des joueurs gérés dans l'admin (Joueurs › Achats). Article acquis : date et « offert par l'administration » ; les acquisitions
-- d'avant cette date reprennent la date de leur paiement. `image_v` = empreinte de l'image d'un article (adresse /shop/image/<id>?v=…, gardée par le navigateur).
ALTER TABLE cosmetic_owned ADD COLUMN IF NOT EXISTS gift BOOL NOT NULL DEFAULT false, ADD COLUMN IF NOT EXISTS acquired_at TIMESTAMPTZ;
ALTER TABLE guild_crests ADD COLUMN IF NOT EXISTS gift BOOL NOT NULL DEFAULT false, ADD COLUMN IF NOT EXISTS acquired_at TIMESTAMPTZ;
UPDATE cosmetic_owned o SET acquired_at=(SELECT max(p.paid_at) FROM payments p WHERE p.status='paid' AND p.account_id=o.account_id AND p.cosmetic_id=o.cosmetic_id) WHERE o.acquired_at IS NULL;
UPDATE guild_crests o SET acquired_at=(SELECT max(p.paid_at) FROM payments p WHERE p.status='paid' AND p.guild_id=o.guild_id AND p.cosmetic_id=o.cosmetic_id) WHERE o.acquired_at IS NULL;
ALTER TABLE cosmetic_owned ALTER COLUMN acquired_at SET DEFAULT now();
ALTER TABLE guild_crests ALTER COLUMN acquired_at SET DEFAULT now();
ALTER TABLE cosmetics ADD COLUMN IF NOT EXISTS image_v TEXT GENERATED ALWAYS AS (left(md5(image), 8)) STORED;
-- `animated` : GIF, ou WebP dont le drapeau d'animation est levé (octet 20 du fichier) — étiquette « Animé » de la boutique.
ALTER TABLE cosmetics ADD COLUMN IF NOT EXISTS animated BOOL GENERATED ALWAYS AS (CASE WHEN image LIKE 'data:image/gif%' THEN true
  WHEN image LIKE 'data:image/webp;base64,%' AND length(image) > 60 THEN get_byte(decode(substr(image, 24, 32), 'base64'), 15) = 88 AND get_byte(decode(substr(image, 24, 32), 'base64'), 20) & 2 = 2 ELSE false END) STORED;
