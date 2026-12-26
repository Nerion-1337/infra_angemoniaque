SET search_path TO game_schema;
-- 9A : messagerie de l'administration (admin › Emails) : emails envoyés (automatiques et écrits par un admin) et reçus sur le domaine.
-- Numérotation : après 99, « 9A » à « 9Z » (l'ordre des fichiers est alphabétique partout : initdb, scripts/migrate.sh, CI).
CREATE TABLE IF NOT EXISTS emails (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  direction TEXT NOT NULL CHECK (direction IN ('in','out')),
  kind TEXT NOT NULL DEFAULT 'manual' CHECK (kind IN ('manual','system')),   -- system : confirmation, mot de passe oublié…
  provider_id TEXT UNIQUE,                                                    -- identifiant chez le fournisseur (Resend) : pas de doublon à la relève
  message_id TEXT,                                                            -- Message-ID (fil de réponse)
  from_addr TEXT NOT NULL,
  to_addrs TEXT[] NOT NULL DEFAULT '{}',
  cc_addrs TEXT[] NOT NULL DEFAULT '{}',
  bcc_addrs TEXT[] NOT NULL DEFAULT '{}',
  reply_to TEXT,
  subject TEXT NOT NULL DEFAULT '',
  html TEXT,
  body TEXT,
  attachments JSONB NOT NULL DEFAULT '[]',                                    -- nom, type, taille (contenu jamais stocké)
  status TEXT NOT NULL CHECK (status IN ('sent','failed','received')),
  error TEXT,
  author_id INT REFERENCES accounts(id) ON DELETE SET NULL,
  read_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ,                                                     -- supprimé : contenu vidé, ligne gardée pour ne pas être relevée à nouveau
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS emails_box ON emails(direction, created_at DESC) WHERE deleted_at IS NULL;
