---
title: Migrations 71-73, 89, 96, 97 : options payantes (Stripe), cosmétiques, places de personnage et de stockage, apparence 3D des races et rangs
slug: payments-schema
status: done
updated: 2026-12-29
files:
  - db/97_stockage_payant.sql
  - db/89_boutique_spectre.sql
  - db/71_paiements.sql
  - db/72_boutique_images.sql
  - db/73_boutique_mascottes.sql
  - db/96_boutique_lot3.sql
  - db/9F_boutique_lot4.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma des options payantes et des apparences 3D ; premiers articles de la boutique.

## Business rules
- (97) `storage_offers` (bag / chest / guild_chest : prix > 0, places par achat, achats max, active ; 3 offres livrées 1,99 / 1,99 / 2,99 €, +5 places, 4 achats), `characters.<kind>_paid_slots` / `_paid_buys`, `payments.storage_kind`, contrainte `payments_kind_check` recréée avec `storage`. Idempotente.
- Migration 89 : 5 avatars de boutique pour la race Spectre (Spectre du Linceul 1,99 €, Dame des Brumes 1,99 €, Veilleur des Tombes, Revenant Écarlate, Âme Errante 1,49 €), WebP 256×256 style mascotte, idempotente par type + nom ; comme les 72-73 des autres races.
- `cosmetics` : kind avatar|crest|look, race (NULL = toutes), name, image (data URL, avatar/blason) XOR model (clé d'apparence, look), price_cents 0..1e6 (0 = gratuit), active, sort_order.
- `cosmetic_owned(account_id, cosmetic_id)`, `guild_crests(guild_id, cosmetic_id)` : acquisitions (cascade).
- `accounts.extra_slots` (≥ 0), `char_slot_prices(slot, price_cents > 0)`, `pay_settings` (ligne unique : max_characters NULL = sans plafond, currency ISO minuscule, défaut eur).
- `payments` : compte, kind cosmetic|slot, article, personnage / guilde cibles, slot, label, montant > 0, devise, `stripe_session` unique, statut pending|paid|expired|failed, dates.
- `characters.look`, `characters.avatar_id`, `guilds.crest_id`, `races.look`, `specializations.look` (clés `^[a-z0-9_]{1,40}$`).
- 71 efface UNE fois les avatars et logos téléversés (décision du 2026-12-05) ; `chk_char_limit` = max_per_account + extra_slots borné par max_characters, jamais sous la base.
- 72 : 5 avatars (un par race + un toutes races, 1,99 / 1,49 €) et 5 blasons (4,99 €), WebP 256 px, idempotente par type + nom.
- 73 : style mascotte (aura lumineuse, contour épais, ombrage) : 16 avatars, 4 par race (1,49 / 1,99 €), et 10 blasons (4,99 / 5,99 €), sort_order 20+, même format ; noms distincts du lot 72 (l'idempotence par nom ignorerait un doublon). Sources SVG générées par script (hors dépôt).
- 96 (2026-12-24) : troisième lot, même style : 15 avatars (3 par race, 1,99 €), 8 blasons (4,99 €), 10 apparences 3D avec équipement (2 par race, 2,99 €, kind look, `model` = clé du catalogue du front, idempotente par clé), sort_order 30+ ; noms d'avatars et de blasons distincts des lots précédents.

- 9F (2026-12-29) : `cosmetics.specialization_id` (article réservé à un rang, NULL = tous ; rang supprimé → NULL) ; quatrième lot : 15 avatars (3 par race, 1,99 €), 4 avatars réservés au rang qui porte l'apparence `spectre_death` (« La Mort » en production), 20 blasons (4 par esprit de race, race NULL, 4,99 €), 15 apparences (3 par race, 2,99 €), sort_order 50+.

## Tests
`scripts/check-sql.sh` ; back `test/integration/shop.test.ts`.
