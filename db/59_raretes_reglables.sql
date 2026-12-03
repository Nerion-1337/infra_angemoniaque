SET search_path TO game_schema;
-- Raretés réglables (admin Règles générales) : la liste (clé, libellé, couleur) vit dans game_config.rarities ; les CHECK figés
-- des sorts et monstres sont retirés (l'API admin valide contre la liste). Idempotent.
ALTER TABLE spells DROP CONSTRAINT IF EXISTS spells_rarity_check;
ALTER TABLE monsters DROP CONSTRAINT IF EXISTS chk_monster_rarity;
INSERT INTO game_config(key, value) VALUES ('rarities', '[
  {"key":"commun","label":"Commun","color":"#b9c0cc"},{"key":"rare","label":"Rare","color":"#59b7ff"},
  {"key":"epique","label":"Épique","color":"#c678f5"},{"key":"legendaire","label":"Légendaire","color":"#ffb347"},
  {"key":"divin","label":"Divin","color":"#ff5f7a"},{"key":"unique","label":"Unique","color":"#7ff5e1"}]') ON CONFLICT (key) DO NOTHING;
