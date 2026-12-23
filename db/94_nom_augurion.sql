SET search_path TO game_schema;
-- 94 : le jeu s'appelle désormais « Augurion » : nom remplacé dans les pages légales (CGU…) déjà en base.
-- Changement de nom seulement : la version des CGU n'augmente pas (aucune nouvelle acceptation demandée aux joueurs).
UPDATE legal_pages SET title = replace(title, 'Angemoniaque', 'Augurion'), body = replace(body, 'Angemoniaque', 'Augurion'), updated_at = now()
  WHERE title LIKE '%Angemoniaque%' OR body LIKE '%Angemoniaque%';
