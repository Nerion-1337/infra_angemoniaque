SET search_path TO game_schema;
-- 9G (2026-12-30) : « Qui peut s'en servir » vaut pour toutes les races de la base (objets, sorts, monstres invocables). Idempotente.
-- `usable_by` : clés de races.key (+ 'monstre', 'structure' pour un objet) ; [] = tout le monde. Anciennes clés : 'humain' → 'human', 'ange' → 'angel'.
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS usable_by JSONB NOT NULL DEFAULT '[]';
UPDATE items  SET usable_by = replace(replace(usable_by::text, '"humain"', '"human"'), '"ange"', '"angel"')::jsonb WHERE usable_by ?| ARRAY['humain', 'ange'];
UPDATE spells SET usable_by = replace(replace(usable_by::text, '"humain"', '"human"'), '"ange"', '"angel"')::jsonb WHERE usable_by ?| ARRAY['humain', 'ange'];
