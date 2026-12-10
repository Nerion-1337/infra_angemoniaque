SET search_path TO game_schema;
-- 83 : Spectre en noir (demande du 2026-12-10) ; seulement si la couleur n'a pas été changée en admin depuis la migration 82.
UPDATE races SET color = '#18181f' WHERE key = 'spectre' AND color = '#9fb4c8';
