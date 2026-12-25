SET search_path TO game_schema;
-- 83 : couleur du Spectre #292929 (choix du 2026-12-10, sombre mais lisible) ; seulement si elle n'a pas été changée en admin depuis la migration 82.
UPDATE races SET color = '#292929' WHERE key = 'spectre' AND color IN ('#9fb4c8', '#18181f');
