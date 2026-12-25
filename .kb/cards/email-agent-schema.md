---
title: Migrations 90-95 : email vérifié, liens par email, constats de l'agent, tutoriel par compte, blocage de compte, nom Augurion, connexions des comptes
slug: email-agent-schema
status: done
updated: 2026-12-24
files:
  - db/94_nom_augurion.sql
  - db/95_connexions.sql
  - db/93_blocage_compte.sql
  - db/92_tutoriel.sql
  - db/90_verification_email.sql
  - db/91_agent_retours.sql
symbols:
  - 
tests:
  - scripts/check-sql.sh
---
## Purpose
Schéma de la vérification d'email et du mot de passe oublié (back card email-verification) et des retours de l'agent de maintenance (back card server-agent-api).

## Business rules
- accounts.email_verified_at : NULL = email à vérifier ; la migration marque vérifiés tous les comptes existants (pas de blocage des anciens joueurs).
- account_tokens : empreinte SHA-256 du jeton seulement (clé primaire), type verify | reset, expiration, used_at (usage unique).
- agent_findings : kind incident | bug | improvement, reproducible (NULL = non testé), solution, prompt, theme (statistiques), report_ids (bug_reports.id), status new | accepted | done | rejected.
- 92 : `accounts.tutorial_done_at` (NULL = tutoriel à montrer) ; comptes ayant déjà un personnage marqués vus, comptes sans personnage le verront (back card account-settings).
- 93 : `accounts.blocked_at` (NULL = actif) : compte bloqué par l'admin, plus aucune session (back card account-admin).
- 94 : le jeu s'appelle « Augurion » : nom remplacé dans les pages légales en base (version des CGU inchangée). Identifiants techniques (base angemoniaque, projets / images Docker, certificat TLS) volontairement inchangés.

- 95 : `account_logins` (compte, IP, user-agent, première / dernière fois, nombre de sessions ; clé = les trois ; suppression en cascade avec le compte ; index ip et last_seen) pour admin › Comptes (back card account-admin). La politique de confidentialité (legal_pages 'privacy') déclare désormais IP, navigateur / appareil, pays / ville estimés par une base locale, sans tiers, 12 mois.

## Pitfalls
- Fichiers sans marqueur : appliqués par scripts/migrate.sh s'ils manquent (rejouables : IF NOT EXISTS).
