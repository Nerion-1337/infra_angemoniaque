SET search_path TO game_schema;
-- 85 : IA apprise par renforcement (back/ml) : par monstre posé, « rules » (règles, défaut) ou « learned » (modèle ; hors combat et
-- pour toute action impossible, les règles décident).
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_mode TEXT NOT NULL DEFAULT 'rules' CHECK (ai_mode IN ('rules', 'learned'));
