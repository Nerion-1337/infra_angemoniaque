SET search_path TO game_schema;
-- 9H (2026-12-30) : premier équipement, premiers sorts et outils de récolte (rareté commune, bas niveau). Idempotente (par nom ; rien n'est
-- écrasé : un objet, un sort ou une ressource déjà réglés gardent leurs valeurs). Tout se modifie dans l'admin.
--  - un ensemble complet par race principale (Humain, Ange, Démon) : arme, arme à distance, bouclier, tête, torse, pieds, collier, bague, bracelet ;
--  - six sorts par race, appris par leur parchemin (ressources communes de leur monde) ; armes et sorts : 1 XP par utilisation ;
--  - cinq outils (toutes races, sac ou équipés), exigés pour récolter ; stock par case et repousse par heure selon la rareté de la ressource.
CREATE TEMP TABLE IF NOT EXISTS n_items(name text, slot text, race text, price int, armor int, magic_armor int, str int, agi int, dmg int, xp int, bonuses jsonb, two boolean, ranged boolean, reach int, full_at int, p1 int, p2 int);
INSERT INTO n_items VALUES
('Épée du milicien','weapon','human',20,0,0,1,0,1,1,'{}',false,false,1,NULL,100,100),
('Arc de chasse','weapon','human',25,0,0,0,0,1,1,'{}',true,true,4,3,60,80),
('Écu du milicien','shield','human',15,2,0,0,0,0,0,'{}',false,false,1,NULL,100,100),
('Casque du milicien','head','human',12,1,0,0,0,0,0,'{"hp_max": 3}',false,false,1,NULL,100,100),
('Gambison du milicien','chest','human',18,2,0,0,0,0,0,'{"hp_max": 5}',false,false,1,NULL,100,100),
('Bottes du milicien','foot','human',12,0,0,0,1,0,0,'{}',false,false,1,NULL,100,100),
('Médaille du milicien','amulet','human',15,0,0,0,0,0,0,'{"recovery": 1}',false,false,1,NULL,100,100),
('Anneau du milicien','ring','human',15,0,0,1,0,0,0,'{}',false,false,1,NULL,100,100),
('Brassard du milicien','bracelet','human',12,0,0,0,0,0,0,'{"energy_max": 3}',false,false,1,NULL,100,100),
('Lance de l’aube','weapon','angel',22,0,0,0,0,1,1,'{}',false,false,2,NULL,100,100),
('Arc de lumière','weapon','angel',25,0,0,0,1,1,1,'{}',true,true,4,4,60,100),
('Égide de l’aube','shield','angel',15,1,1,0,0,0,0,'{}',false,false,1,NULL,100,100),
('Diadème de l’aube','head','angel',12,0,1,0,0,0,0,'{"see": 1}',false,false,1,NULL,100,100),
('Tunique de l’aube','chest','angel',18,1,2,0,0,0,0,'{}',false,false,1,NULL,100,100),
('Sandales de l’aube','foot','angel',12,0,0,0,1,0,0,'{}',false,false,1,NULL,100,100),
('Larme de l’aube','amulet','angel',15,0,0,0,0,0,0,'{"energy_max": 5}',false,false,1,NULL,100,100),
('Alliance de l’aube','ring','angel',15,0,1,0,0,0,0,'{"energy_max": 2}',false,false,1,NULL,100,100),
('Ruban de l’aube','bracelet','angel',12,0,0,0,0,0,0,'{"recovery": 1}',false,false,1,NULL,100,100),
('Hachette de braise','weapon','demon',22,0,0,2,-1,1,1,'{}',false,false,1,NULL,100,100),
('Fronde de braise','weapon','demon',25,0,0,1,0,1,1,'{}',true,true,3,2,80,60),
('Targe de braise','shield','demon',15,1,0,0,0,0,0,'{"hp_max": 5}',false,false,1,NULL,100,100),
('Heaume cornu de braise','head','demon',12,1,0,1,0,0,0,'{}',false,false,1,NULL,100,100),
('Cuirasse de braise','chest','demon',18,2,0,0,0,0,0,'{"hp_max": 8}',false,false,1,NULL,100,100),
('Sabots de braise','foot','demon',12,1,0,0,0,0,0,'{"hp_max": 3}',false,false,1,NULL,100,100),
('Croc de braise','amulet','demon',15,0,0,0,0,0,0,'{"hp_max": 10}',false,false,1,NULL,100,100),
('Chevalière de braise','ring','demon',15,0,0,1,0,0,0,'{}',false,false,1,NULL,100,100),
('Chaîne de braise','bracelet','demon',12,0,0,0,0,0,0,'{"recovery": 1}',false,false,1,NULL,100,100),
('Hache de bûcheron','tool',NULL,8,0,0,0,0,0,0,'{}',false,false,1,NULL,100,100),
('Pioche de mineur','tool',NULL,8,0,0,0,0,0,0,'{}',false,false,1,NULL,100,100),
('Faucille d’herboriste','tool',NULL,8,0,0,0,0,0,0,'{}',false,false,1,NULL,100,100),
('Pelle de fouille','tool',NULL,8,0,0,0,0,0,0,'{}',false,false,1,NULL,100,100),
('Gaffe de pêcheur','tool',NULL,8,0,0,0,0,0,0,'{}',false,false,1,NULL,100,100);
INSERT INTO items(name,slot,rarity,price,shop,shop_stock,armor,magic_armor,strength_bonus,agility_bonus,weapon_damage,xp_use,bonuses,two_handed,ranged,reach,full_power_at,power_start,power_end,usable_by,shop_races)
  SELECT n.name, n.slot, 'commun', n.price, true, 100000, n.armor, n.magic_armor, n.str, n.agi, n.dmg, n.xp, n.bonuses, n.two, n.ranged, n.reach, n.full_at, n.p1, n.p2,
    CASE WHEN n.race IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(n.race) END, CASE WHEN n.race IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(n.race) END
  FROM n_items n WHERE NOT EXISTS (SELECT 1 FROM items i WHERE i.name=n.name);

CREATE TEMP TABLE IF NOT EXISTS n_spells(name text, race text, energy int, cooldown numeric, description text, effects jsonb, resources jsonb);
INSERT INTO n_spells VALUES
('Trait d’acier','human',8,0,'Un éclat de métal lancé d’un geste : dégâts immédiats.','{"target": "single", "range": 4, "radius": 0, "affects": "enemies", "damage": 8, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 0, "stats": []}','{"mithril": 4, "lorien": 3}'),
('Entaille envenimée','human',8,0,'Une plaie qui saigne et brûle : dégâts chaque heure.','{"target": "single", "range": 2, "radius": 0, "affects": "enemies", "damage": 3, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 4, "stats": []}','{"chardon_sang": 4, "pissenlit_tempete": 3}'),
('Premiers soins','human',8,0,'Referme les plaies d’un allié proche, ou les vôtres.','{"target": "single", "range": 2, "radius": 0, "affects": "allies", "damage": 0, "heal": 10, "instantDamage": 0, "instantHeal": 0, "durationH": 0, "stats": []}','{"lavande_crepusculaire": 5, "gingembre_marees": 3}'),
('Repos du campement','human',10,6,'Vos forces reviennent peu à peu.','{"target": "single", "range": 0, "radius": 0, "affects": "all", "damage": 0, "heal": 3, "instantDamage": 0, "instantHeal": 0, "durationH": 6, "stats": []}','{"shinju": 4, "lavande_crepusculaire": 3}'),
('Ardeur du milicien','human',10,2,'Votre bras se fait plus lourd pendant deux heures.','{"target": "single", "range": 0, "radius": 0, "affects": "all", "damage": 0, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 2, "stats": [{"stat": "strength", "value": 2}]}','{"adamantine": 4, "adam": 3}'),
('Garde haute','human',10,2,'Vous vous couvrez mieux pendant deux heures.','{"target": "single", "range": 0, "radius": 0, "affects": "all", "damage": 0, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 2, "stats": [{"stat": "armor", "value": 2}]}','{"ebonite": 4, "weirwood": 3}'),
('Éclat de l’aube','angel',8,0,'Un rai de lumière frappe la cible.','{"target": "single", "range": 5, "radius": 0, "affects": "enemies", "damage": 7, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 0, "stats": []}','{"cristal_aube": 4, "bois_halo": 3}'),
('Lumière persistante','angel',8,0,'La lumière reste sur la cible et la consume chaque heure.','{"target": "single", "range": 4, "radius": 0, "affects": "enemies", "damage": 2, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 6, "stats": []}','{"lys_aurore": 4, "sel_grace": 3}'),
('Grâce apaisante','angel',8,0,'Soigne un allié à distance, ou vous-même.','{"target": "single", "range": 4, "radius": 0, "affects": "allies", "damage": 0, "heal": 9, "instantDamage": 0, "instantHeal": 0, "durationH": 0, "stats": []}','{"ble_celeste": 5, "nenuphar_aube": 3}'),
('Halo bienfaisant','angel',12,4,'Une douce clarté soigne vos alliés autour de vous, chaque heure.','{"target": "area", "range": 0, "radius": 2, "affects": "allies", "damage": 0, "heal": 2, "instantDamage": 0, "instantHeal": 0, "durationH": 4, "stats": []}','{"cedre_nacre": 4, "lys_aurore": 4}'),
('Plumes légères','angel',10,2,'Un allié devient plus agile pendant deux heures.','{"target": "single", "range": 3, "radius": 0, "affects": "allies", "damage": 0, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 2, "stats": [{"stat": "agility", "value": 2}]}','{"roseau_chant": 4, "bois_halo": 3}'),
('Voile de pureté','angel',10,2,'Un allié résiste mieux à la magie pendant deux heures.','{"target": "single", "range": 3, "radius": 0, "affects": "allies", "damage": 0, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 2, "stats": [{"stat": "magic_armor", "value": 2}]}','{"marbre_blanc": 4, "sable_dore": 3}'),
('Crachat de flammes','demon',9,0,'Une gerbe de feu, à courte portée.','{"target": "single", "range": 3, "radius": 0, "affects": "enemies", "damage": 10, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 0, "stats": []}','{"soufre": 4, "pavot_braise": 3}'),
('Braise tenace','demon',9,0,'La braise s’accroche et brûle chaque heure.','{"target": "single", "range": 3, "radius": 0, "affects": "enemies", "damage": 4, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 3, "stats": []}','{"coeur_magma": 3, "mousse_cendre": 4}'),
('Sang bouillant','demon',8,0,'Votre sang bout et referme vos plaies.','{"target": "single", "range": 0, "radius": 0, "affects": "all", "damage": 0, "heal": 11, "instantDamage": 0, "instantHeal": 0, "durationH": 0, "stats": []}','{"lotus_sang": 5, "epine_sang": 3}'),
('Chaleur infernale','demon',10,4,'La chaleur des Enfers vous régénère chaque heure.','{"target": "single", "range": 0, "radius": 0, "affects": "all", "damage": 0, "heal": 4, "instantDamage": 0, "instantHeal": 0, "durationH": 4, "stats": []}','{"bois_cendre": 4, "sel_fournaise": 3}'),
('Rage des Enfers','demon',10,1,'Une heure de fureur : bien plus fort, un peu moins protégé.','{"target": "single", "range": 0, "radius": 0, "affects": "all", "damage": 0, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 1, "stats": [{"stat": "strength", "value": 3}, {"stat": "armor", "value": -1}]}','{"fer_infernal": 4, "poudre_os": 3}'),
('Malédiction de faiblesse','demon',10,2,'La cible perd de sa force pendant deux heures.','{"target": "single", "range": 3, "radius": 0, "affects": "enemies", "damage": 0, "heal": 0, "instantDamage": 0, "instantHeal": 0, "durationH": 2, "stats": [{"stat": "strength", "value": -2}]}','{"obsidienne": 4, "roseau_fumee": 3}');
INSERT INTO spells(name,rarity,energy_cost,cooldown_h,description,effects,xp_use,usable_by,shop,price)
  SELECT n.name, 'commun', n.energy, n.cooldown, n.description, n.effects, 1, jsonb_build_array(n.race), false, 15 FROM n_spells n WHERE NOT EXISTS (SELECT 1 FROM spells s WHERE s.name=n.name);
-- Parchemins : en vente à l'hôtel de ville de la race ; appris contre des ressources communes.
INSERT INTO items(name,slot,rarity,price,shop,shop_stock,data,usable_by,shop_races)
  SELECT 'Parchemin : ' || n.name, 'scroll', 'commun', 15, true, 100000, '{"kind":"recipe"}', jsonb_build_array(n.race), jsonb_build_array(n.race) FROM n_spells n WHERE NOT EXISTS (SELECT 1 FROM items i WHERE i.name='Parchemin : ' || n.name);
INSERT INTO recipes(scroll_item_id,target_kind,target_id,resources,races,energy_cost)
  SELECT i.id, 'spell', (SELECT min(s.id) FROM spells s WHERE s.name=n.name), n.resources, jsonb_build_array(n.race), 5 FROM n_spells n JOIN items i ON i.name='Parchemin : ' || n.name ON CONFLICT (scroll_item_id) DO NOTHING;

CREATE TEMP TABLE IF NOT EXISTS n_res(resource text, tool text, stock int, regen int);
INSERT INTO n_res VALUES
('yggdrasil','Hache de bûcheron',2,1),
('lorien','Hache de bûcheron',10,2),
('shinju','Hache de bûcheron',10,2),
('adam','Hache de bûcheron',10,2),
('weirwood','Hache de bûcheron',10,2),
('verre_dragon','Pioche de mineur',4,1),
('adamantine','Pioche de mineur',10,2),
('mithril','Pioche de mineur',10,2),
('uru','Pioche de mineur',10,2),
('ebonite','Pioche de mineur',10,2),
('cristal_givre','Pioche de mineur',4,1),
('prisme_ether','Pioche de mineur',4,1),
('granit_marin','Pioche de mineur',10,2),
('corail_abyssal','Gaffe de pêcheur',10,2),
('sable_noir','Pelle de fouille',10,2),
('perle_ecume','Gaffe de pêcheur',4,1),
('nenuphar_spectres','Faucille d’herboriste',10,2),
('gingembre_marees','Faucille d’herboriste',10,2),
('pissenlit_tempete','Faucille d’herboriste',10,2),
('tresle_six_feuilles','Faucille d’herboriste',4,1),
('lavande_crepusculaire','Faucille d’herboriste',10,2),
('chardon_sang','Faucille d’herboriste',10,2),
('rose_sables','Faucille d’herboriste',10,2),
('pavot_braise','Faucille d’herboriste',10,2),
('mousse_cendre','Faucille d’herboriste',10,2),
('fleur_soufre','Faucille d’herboriste',4,1),
('bois_cendre','Hache de bûcheron',10,2),
('epine_sang','Hache de bûcheron',10,2),
('ebene_infernale','Hache de bûcheron',4,1),
('obsidienne','Pioche de mineur',10,2),
('fer_infernal','Pioche de mineur',10,2),
('soufre','Pioche de mineur',10,2),
('coeur_magma','Pioche de mineur',10,2),
('sel_fournaise','Pelle de fouille',10,2),
('poudre_os','Pelle de fouille',10,2),
('croc_fossile','Pelle de fouille',4,1),
('lotus_sang','Faucille d’herboriste',10,2),
('roseau_fumee','Faucille d’herboriste',10,2),
('poix_noire','Gaffe de pêcheur',10,2),
('corail_fiel','Gaffe de pêcheur',4,1),
('perle_larmes','Gaffe de pêcheur',4,1),
('lys_aurore','Faucille d’herboriste',10,2),
('ble_celeste','Faucille d’herboriste',10,2),
('rose_grace','Faucille d’herboriste',4,1),
('bois_halo','Hache de bûcheron',10,2),
('cedre_nacre','Hache de bûcheron',10,2),
('saule_cristal','Hache de bûcheron',4,1),
('marbre_blanc','Pioche de mineur',10,2),
('or_celeste','Pioche de mineur',10,2),
('cristal_aube','Pioche de mineur',10,2),
('larme_lumiere','Pioche de mineur',4,1),
('sel_grace','Pelle de fouille',10,2),
('sable_dore','Pelle de fouille',10,2),
('nenuphar_aube','Faucille d’herboriste',10,2),
('roseau_chant','Faucille d’herboriste',10,2),
('ecume_benie','Gaffe de pêcheur',10,2),
('corail_ivoire','Gaffe de pêcheur',10,2),
('perle_nacree','Gaffe de pêcheur',4,1),
('poussiere_voile','Pelle de fouille',10,2),
('eclat_voile','Pioche de mineur',10,2),
('asphodele_spectrale','Faucille d’herboriste',2,1),
('saule_lamentations','Hache de bûcheron',2,1),
('ame_cristallisee','Pioche de mineur',2,1);
-- Une ressource déjà réglée dans l'admin (conditions ou stock par case) n'est pas touchée.
INSERT INTO resource_rules(resource,harvest,cell_stock,cell_regen_per_h)
  SELECT n.resource, jsonb_build_object('groups', jsonb_build_array(jsonb_build_object('items', jsonb_build_array(jsonb_build_object('itemId', (SELECT min(i.id) FROM items i WHERE i.name=n.tool), 'qty', 1)),
    'divine', null, 'spellId', null, 'resources', '{}'::jsonb, 'gold', 0, 'minRank', 0, 'ranks', '[]'::jsonb, 'races', '[]'::jsonb, 'minXp', 0, 'death', null, 'consume', false))), n.stock, n.regen FROM n_res n
  ON CONFLICT (resource) DO UPDATE SET harvest=EXCLUDED.harvest, cell_stock=EXCLUDED.cell_stock, cell_regen_per_h=EXCLUDED.cell_regen_per_h
  WHERE resource_rules.cell_stock IS NULL AND COALESCE(jsonb_array_length(resource_rules.harvest->'groups'), 0) = 0;
DROP TABLE n_items, n_spells, n_res;
