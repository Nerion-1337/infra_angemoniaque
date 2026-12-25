SET search_path TO game_schema;
-- 91 : retours de l'agent de maintenance du serveur (API /agent/*, admin « Agent IA ») : incidents, bugs signalés
-- (reproduits ou non, solution, prompt de développement) et demandes d'amélioration regroupées par thème (statistiques).
CREATE TABLE IF NOT EXISTS agent_findings (
  id SERIAL PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN ('incident','bug','improvement')),
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  reproducible BOOLEAN,               -- bug : reproduit (true), non reproduit (false), pas encore testé (NULL)
  solution TEXT,
  prompt TEXT,                        -- prompt prêt à transmettre au développement
  theme TEXT,                         -- amélioration : thème commun (regroupement, statistiques)
  report_ids INT[] NOT NULL DEFAULT '{}',   -- signalements de joueurs concernés (bug_reports.id)
  status TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new','accepted','done','rejected')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS agent_findings_kind ON agent_findings(kind, status, created_at DESC);
