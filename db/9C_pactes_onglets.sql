SET search_path TO game_schema;
-- 9C : pactes réglés rang par rang, pour toutes les races. Idempotent.
-- `pact_groups` : onglets de compositions, en nombre libre (admin › Pacte) ; chaque composition appartient à un onglet
-- (`pact_tiers.group_id`, remplace `pact_tiers.realm`, colonne gardée mais plus lue).
-- `specializations.pact_patron` : ce rang propose des pactes (toutes races) ; `pact_group_id` : l'onglet dont il dispose.
CREATE TABLE IF NOT EXISTS pact_groups (
  id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  sort INT  NOT NULL DEFAULT 0
);
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='game_schema' AND table_name='pact_tiers' AND column_name='group_id') THEN
    INSERT INTO pact_groups(name, sort) VALUES ('Anges · Démons', 1), ('Demi-dieux', 2);
    ALTER TABLE pact_tiers ADD COLUMN group_id INT REFERENCES pact_groups(id) ON DELETE CASCADE;
    UPDATE pact_tiers SET group_id = (SELECT id FROM pact_groups WHERE name = CASE realm WHEN 'demigod' THEN 'Demi-dieux' ELSE 'Anges · Démons' END);
    ALTER TABLE pact_tiers ALTER COLUMN group_id SET NOT NULL;
    ALTER TABLE pact_tiers DROP CONSTRAINT IF EXISTS pact_tiers_realm_name_key;
    ALTER TABLE pact_tiers ADD CONSTRAINT pact_tiers_group_name_key UNIQUE (group_id, name);
    ALTER TABLE specializations ADD COLUMN pact_group_id INT REFERENCES pact_groups(id);
    -- Mêmes droits qu'avant : tous les rangs Ange / Démon, et les rangs humains déjà cochés. Ailleurs la case était sans effet
    -- (copiée des Humains à la création des Spectres) : décochée.
    UPDATE specializations SET pact_patron = true, pact_group_id = (SELECT id FROM pact_groups WHERE name='Anges · Démons') WHERE race IN ('angel', 'demon');
    UPDATE specializations SET pact_group_id = (SELECT id FROM pact_groups WHERE name='Demi-dieux') WHERE race = 'human' AND pact_patron;
    UPDATE specializations SET pact_patron = false WHERE race NOT IN ('human', 'angel', 'demon');
  END IF;
END $$;
