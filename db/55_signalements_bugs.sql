SET search_path TO game_schema;
-- Lot du 2026-12-02. Idempotent.
-- Signalements de bug par les joueurs : description, contexte (personnage, page, écran), jusqu'à 3 images (2 Mo max chacune, déjà
-- compressées par le navigateur), statut (nouveau → vu par l'équipe → clos), fil de messages joueur ↔ équipe (mod / admin).
-- Lu / non lu : `user_read_at` (dernier passage du joueur) et `staff_read_at` (dernier passage de l'équipe) comparés aux messages.
CREATE TABLE IF NOT EXISTS bug_reports (
  id            SERIAL PRIMARY KEY,
  account_id    INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  character_id  INT REFERENCES characters(id) ON DELETE SET NULL,
  body          TEXT NOT NULL CHECK (length(body) BETWEEN 10 AND 4000),
  context       JSONB NOT NULL DEFAULT '{}',
  status        TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'seen', 'closed')),
  seen_at       TIMESTAMPTZ,
  closed_at     TIMESTAMPTZ,
  user_read_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  staff_read_at TIMESTAMPTZ,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_bug_reports_account ON bug_reports(account_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_bug_reports_status ON bug_reports(status, updated_at DESC);
CREATE TABLE IF NOT EXISTS bug_report_images (
  id         SERIAL PRIMARY KEY,
  report_id  INT NOT NULL REFERENCES bug_reports(id) ON DELETE CASCADE,
  mime       TEXT NOT NULL CHECK (mime IN ('image/jpeg', 'image/png', 'image/webp')),
  data       BYTEA NOT NULL CHECK (octet_length(data) <= 2097152)
);
CREATE INDEX IF NOT EXISTS idx_bug_report_images ON bug_report_images(report_id);
CREATE TABLE IF NOT EXISTS bug_report_messages (
  id         SERIAL PRIMARY KEY,
  report_id  INT NOT NULL REFERENCES bug_reports(id) ON DELETE CASCADE,
  account_id INT REFERENCES accounts(id) ON DELETE SET NULL,
  staff      BOOLEAN NOT NULL,
  body       TEXT NOT NULL CHECK (length(body) BETWEEN 1 AND 4000),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_bug_report_messages ON bug_report_messages(report_id, id);
