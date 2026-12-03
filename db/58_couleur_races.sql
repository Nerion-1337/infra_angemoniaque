SET search_path TO game_schema;
-- Couleur de chaque race, réglable dans l'admin et appliquée partout en jeu ; valeurs par défaut = couleurs actuelles du jeu.
UPDATE races r SET color = d.c FROM (VALUES ('human','#d9b47a'),('demon','#ec623c'),('angel','#bfe4ff'),('nephilim','#b28cff')) d(k, c)
 WHERE r.key = d.k AND (r.color IS NULL OR r.color !~ '^#[0-9a-fA-F]{6}$');
