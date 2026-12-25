SET search_path TO game_schema;
-- 87 : IA « berserker » (back src/game/monsterRl.ts, 2e modèle) : elle voit aussi la vie, l'énergie et l'équipement des joueurs.
-- Mode choisi par monstre posé, ou activé automatiquement quand TOUTES les conditions `ai_berserk_when` sont remplies :
-- [{ kind: item|spell|resource, ref, min }] = au moins `min` exemplaires chez les joueurs (même comptage que respawn_limits).
ALTER TABLE monsters DROP CONSTRAINT IF EXISTS monsters_ai_mode_check;
ALTER TABLE monsters ADD CONSTRAINT monsters_ai_mode_check CHECK (ai_mode IN ('rules', 'learned', 'berserker'));
ALTER TABLE monsters ADD COLUMN IF NOT EXISTS ai_berserk_when JSONB NOT NULL DEFAULT '[]'::jsonb;
