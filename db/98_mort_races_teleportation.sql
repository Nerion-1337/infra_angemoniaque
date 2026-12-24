SET search_path TO game_schema;
-- 98 : mort en un lieu comme condition de transformation (races.access.groups[].death) ; le Spectre naît d'un Humain mort au cercle du Monde des Morts.
-- Races qui ne s'attaquent pas par carte : game_config `race_pvp` (absent = toutes s'attaquent). Téléportation : clés de spells.effects, sans colonne.
-- Le réglage du Spectre n'est posé qu'à la création de la table (rejouable sans écraser l'admin) et seulement si son accès est resté celui d'origine
-- (être Humain, rien d'autre). Lieu : même case que DEAD_CIRCLE (back/src/game/terrain.ts, front/src/lib/terrain.js).
DO $$ BEGIN
  IF to_regclass('game_schema.character_deaths') IS NULL THEN
    CREATE TABLE character_deaths (
      id BIGSERIAL PRIMARY KEY, character_id INT NOT NULL REFERENCES characters(id) ON DELETE CASCADE, race TEXT NOT NULL,
      map_id INT NOT NULL REFERENCES maps(id) ON DELETE CASCADE, coord_x INT NOT NULL, coord_y INT NOT NULL, died_at TIMESTAMPTZ NOT NULL DEFAULT now());
    CREATE INDEX character_deaths_who ON character_deaths(character_id, map_id);
    UPDATE races SET access = jsonb_set(access, '{groups,0,death}', '{"mapId":3,"x":21,"y":13,"radius":2}')
      WHERE key = 'spectre' AND jsonb_array_length(access->'groups') = 1 AND access->'groups'->0->'races' = '["human"]'
        AND ((access->'groups'->0) - 'races') <@ '{"items":[],"divine":null,"spellId":null,"resources":{},"gold":0,"minRank":0,"ranks":[],"minXp":0,"consume":false}';
  END IF;
END $$;
