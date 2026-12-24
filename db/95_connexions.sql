SET search_path TO game_schema;
-- 95 : connexions des comptes (admin › Joueurs › Comptes) : une ligne par compte + IP + navigateur (user-agent) avec première et
-- dernière utilisation et nombre de sessions. Finalité : sécurité et repérage des comptes multiples (IP partagée).
-- Conservées 12 mois après leur dernière utilisation (purge au tick horaire, lib/logins.ts).
CREATE TABLE IF NOT EXISTS account_logins (
  account_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  ip TEXT NOT NULL,
  user_agent TEXT NOT NULL DEFAULT '',
  first_seen TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen TIMESTAMPTZ NOT NULL DEFAULT now(),
  hits INT NOT NULL DEFAULT 1,
  PRIMARY KEY (account_id, ip, user_agent)
);
CREATE INDEX IF NOT EXISTS account_logins_ip ON account_logins(ip);
CREATE INDEX IF NOT EXISTS account_logins_seen ON account_logins(last_seen);
-- Politique de confidentialité : ces journaux sont déclarés (durée « Données de connexion : 1 an » déjà annoncée).
UPDATE legal_pages SET body = replace(body, 'journaux techniques (date de connexion, erreurs).',
  'journaux de connexion (date, adresse IP, navigateur et type d''appareil, pays et ville déduits de l''adresse IP par une base installée sur nos serveurs, sans transmission à un tiers) et journaux techniques (erreurs).'),
  updated_at = now() WHERE key = 'privacy' AND body LIKE '%journaux techniques (date de connexion, erreurs).%';
