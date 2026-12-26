SET search_path TO game_schema;
-- 9B : admin › Emails : modèles réutilisables et envois programmés.
CREATE TABLE IF NOT EXISTS email_templates (
  id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  subject TEXT NOT NULL DEFAULT '',
  html TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Envoi programmé : la ligne attend dans `emails` (scheduled → sending → sent / failed), lib/outgoing.ts.
ALTER TABLE emails ADD COLUMN IF NOT EXISTS scheduled_at TIMESTAMPTZ;
ALTER TABLE emails ADD COLUMN IF NOT EXISTS claimed_at TIMESTAMPTZ;
ALTER TABLE emails ADD COLUMN IF NOT EXISTS in_reply_to TEXT;
ALTER TABLE emails DROP CONSTRAINT IF EXISTS emails_status_check;
ALTER TABLE emails ADD CONSTRAINT emails_status_check CHECK (status IN ('sent','failed','received','scheduled','sending'));
CREATE INDEX IF NOT EXISTS emails_due ON emails(scheduled_at) WHERE status IN ('scheduled','sending') AND deleted_at IS NULL;
-- Modèle de départ aux couleurs du jeu (styles en ligne : les messageries ignorent les feuilles de style).
INSERT INTO email_templates(name, subject, html) VALUES ('Augurion (base)', '', $html$<div style="background:#14121f;padding:32px 12px;font-family:Georgia,serif">
  <div style="max-width:560px;margin:0 auto;background:#1f1c2e;border:1px solid #4a4260;border-radius:14px;padding:28px;color:#ece6f5">
    <h1 style="margin:0 0 18px;color:#f0d28a;font-size:26px;text-align:center">Augurion</h1>
    <p style="font-size:16px;line-height:1.6">Bonjour,</p>
    <p style="font-size:16px;line-height:1.6">Votre message ici.</p>
    <p style="text-align:center;margin:28px 0"><a href="https://augurion.eu" style="background:#f0d28a;color:#14121f;padding:12px 26px;border-radius:999px;text-decoration:none;font-weight:bold">Rejoindre le jeu</a></p>
    <p style="font-size:13px;color:#a79fbd;text-align:center;margin:24px 0 0">L’équipe Augurion</p>
  </div>
</div>$html$) ON CONFLICT (name) DO NOTHING;
