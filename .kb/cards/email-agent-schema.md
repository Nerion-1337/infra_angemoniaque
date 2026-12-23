---
title: Migrations 90-93 : email vérifié, liens par email, constats de l'agent, tutoriel par compte, blocage de compte
slug: email-agent-schema
status: done
updated: 2026-12-23
files:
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

## Pitfalls
- Fichiers sans marqueur : appliqués par scripts/migrate.sh s'ils manquent (rejouables : IF NOT EXISTS).
