---
title: Migration 55 : signalements de bug ; nginx à 10 Mo
slug: bug-reports-schema
status: done
updated: 2026-12-02
files:
  - db/55_signalements_bugs.sql
  - nginx/nginx.conf
  - nginx/nginx.dev.conf
  - update.sh
  - update.ps1
symbols:
  -
tests:
  - scripts/check-sql.sh
---
## Purpose
Stockage des signalements de bug, de leurs images et du fil de messages.

## Business rules
- `bug_reports` (compte, personnage SET NULL, description 10..4000, contexte JSONB, statut new / seen / closed, seen_at, closed_at, user_read_at, staff_read_at).
- `bug_report_images` (mime jpeg / png / webp, octets ≤ 2 Mo, supprimées avec le signalement) ; `bug_report_messages` (staff vrai / faux, 1..4000).
- nginx : `client_max_body_size 10m` (3 images de 2 Mo en base64) ; update.sh / update.ps1 redémarrent nginx pour qu'il relise sa configuration.

## Tests
Back : `test/integration/bugReports.test.ts`.
