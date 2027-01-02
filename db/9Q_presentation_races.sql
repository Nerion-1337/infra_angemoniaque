SET search_path TO game_schema;
-- 9Q (2027-01-02) : page publique « Races & rangs » (#races). Texte de présentation de chaque race et éléments masqués aux joueurs,
-- pour toute la race (`races.guide_hide` : race, access, traits, stats, req, cap) ou un seul rang (`specializations.guide_hide` : rank, stats, req, cap).
ALTER TABLE races ADD COLUMN IF NOT EXISTS guide_text TEXT NOT NULL DEFAULT '', ADD COLUMN IF NOT EXISTS guide_hide TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE specializations ADD COLUMN IF NOT EXISTS guide_hide TEXT[] NOT NULL DEFAULT '{}';
UPDATE races r SET guide_text=v.t FROM (VALUES
  ('human', 'Nés de la poussière des éclats, fragiles mais tenaces. Les Humains forgent, construisent et s’organisent ; eux seuls portent les Artefacts, et leur ascension peut les mener jusqu’au rang des dieux.'),
  ('angel', 'Gardiens des Reliques, les Anges guident les mortels, soignent et protègent. Ils nouent des pactes avec les Humains et leur prêtent une part de leur lumière.'),
  ('demon', 'Gardiens des Arcanes, les Démons sont puissance brute et ambition sans fond. Leurs pactes offrent beaucoup, et demandent autant.'),
  ('nephilim', 'Ni tout à fait ange, ni tout à fait démon. On ne naît pas Néphilim : on le devient, en réunissant ce que la Brisure avait séparé.'),
  ('spectre', 'Ce qui reste d’un Humain que la mort n’a pas su garder. Les Spectres se jouent des lames, mais craignent la magie ; tout au bout de leur chemin veille La Mort.')
) v(k, t) WHERE r.key=v.k AND r.guide_text='';
