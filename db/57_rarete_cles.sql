SET search_path TO game_schema;
-- Rareté des objets : les objets d'origine (02_extra) portaient le LIBELLÉ (« Rare », « Épique ») au lieu de la clé
-- (rare, epique…) : le filtre de rareté ne les trouvait pas et leur pastille affichait « Commun ». On ramène aux clés.
UPDATE items SET rarity = k.key
  FROM (VALUES ('Commun','commun'),('Rare','rare'),('Épique','epique'),('Epique','epique'),('Légendaire','legendaire'),('Legendaire','legendaire'),('Divin','divin'),('Unique','unique')) k(label, key)
 WHERE items.rarity = k.label;
