---
title: Migrations 71-73 : options payantes (Stripe), cosmétiques, places de personnage, apparence 3D des races et rangs
slug: payments-schema
status: done
updated: 2026-12-12
files:
  - db/89_boutique_spectre.sql
  - db/71_paiements.sql
  - db/72_boutique_images.sql
  - db/73_boutique_mascottes.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma des options payantes et des apparences 3D ; premiers articles de la boutique.

## Business rules
- Migration 89 : 5 avatars de boutique pour la race Spectre (Spectre du Linceul 1,99 €, Dame des Brumes 1,99 €, Veilleur des Tombes, Revenant Écarlate, Âme Errante 1,49 €), WebP 256×256 style mascotte, idempotente par type + nom ; comme les 72-73 des autres races.
- `cosmetics` : kind avatar|crest|look, race (NULL = toutes), name, image (data URL, avatar/blason) XOR model (clé d'apparence, look), price_cents 0..1e6 (0 = gratuit), active, sort_order.
- `cosmetic_owned(account_id, cosmetic_id)`, `guild_crests(guild_id, cosmetic_id)` : acquisitions (cascade).
- `accounts.extra_slots` (≥ 0), `char_slot_prices(slot, price_cents > 0)`, `pay_settings` (ligne unique : max_characters NULL = sans plafond, currency ISO minuscule, défaut eur).
- `payments` : compte, kind cosmetic|slot, article, personnage / guilde cibles, slot, label, montant > 0, devise, `stripe_session` unique, statut pending|paid|expired|failed, dates.
- `characters.look`, `characters.avatar_id`, `guilds.crest_id`, `races.look`, `specializations.look` (clés `^[a-z0-9_]{1,40}$`).
- 71 efface UNE fois les avatars et logos téléversés (décision du 2026-12-05) ; `chk_char_limit` = max_per_account + extra_slots borné par max_characters, jamais sous la base.
- 72 : 5 avatars (un par race + un toutes races, 1,99 / 1,49 €) et 5 blasons (4,99 €), WebP 256 px, idempotente par type + nom.
- 73 : style mascotte (aura lumineuse, contour épais, ombrage) : 16 avatars, 4 par race (1,49 / 1,99 €), et 10 blasons (4,99 / 5,99 €), sort_order 20+, même format ; noms distincts du lot 72 (l'idempotence par nom ignorerait un doublon). Sources SVG générées par script (hors dépôt).

## Tests
`scripts/check-sql.sh` ; back `test/integration/shop.test.ts`.
