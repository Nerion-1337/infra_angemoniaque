SET search_path TO game_schema;
-- 93 : blocage d'un COMPTE par l'admin (en plus du blocage d'un personnage, characters.blocked) : NULL = actif.
-- Un compte bloqué n'obtient plus aucune session (connexion, lien d'activation, Google) ; ses sessions ouvertes sont fermées au blocage.
ALTER TABLE accounts ADD COLUMN IF NOT EXISTS blocked_at TIMESTAMPTZ;
