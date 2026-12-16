SET search_path TO game_schema;
-- 90 : vérification de l'email à l'inscription et mot de passe oublié (liens à usage unique envoyés par email).
-- Comptes existants et comptes Google : considérés vérifiés (Google a déjà vérifié l'adresse ; les anciens comptes ne sont pas bloqués).
ALTER TABLE accounts ADD COLUMN IF NOT EXISTS email_verified_at TIMESTAMPTZ;
UPDATE accounts SET email_verified_at = now() WHERE email_verified_at IS NULL;
-- Jetons des liens : seule leur empreinte SHA-256 est stockée (une fuite de la base ne donne aucun lien utilisable).
CREATE TABLE IF NOT EXISTS account_tokens (
  token_hash TEXT PRIMARY KEY,
  account_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  kind TEXT NOT NULL CHECK (kind IN ('verify','reset')),
  expires_at TIMESTAMPTZ NOT NULL,
  used_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS account_tokens_acc ON account_tokens(account_id, kind);
