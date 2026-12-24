# Graph Report - infra  (2026-12-24)

## Corpus Check
- 114 files · ~32,025 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 7 file(s) not represented in the graph (top: (none) 5, .conf 2)

## Summary
- 359 nodes · 384 edges · 29 communities (21 shown, 8 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `028c88c1`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- options
- services
- with
- environment
- services
- backend
- postgres
- environment
- postgres
- migrator
- services
- postgres
- ngrok
- nginx
- pgadmin
- frontend
- update.sh script
- update.ps1
- Agent de maintenance du serveur Augurion
- AGENTS.md — ia_agent / infra
- angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte)
- migrate.sh
- install.ps1
- install.sh script
- check-sql.sh
- api.sh
- run.sh
- init-tls.sh

## God Nodes (most connected - your core abstractions)
1. `environment` - 14 edges
2. `options` - 12 edges
3. `services` - 10 edges
4. `driver` - 10 edges
5. `services` - 10 edges
6. `backend` - 10 edges
7. `nginx` - 10 edges
8. `backend` - 9 edges
9. `ngrok` - 9 edges
10. `environment` - 9 edges

## Surprising Connections (you probably didn't know these)
- `update.sh script` --calls--> `backup-db.sh script`  [EXTRACTED]
  update.sh → scripts/backup-db.sh

## Import Cycles
- None detected.

## Communities (29 total, 8 thin omitted)

### Community 0 - "options"
Cohesion: 0.06
Nodes (45): logging, container_name, entrypoint, image, logging, restart, volumes, container_name (+37 more)

### Community 1 - "services"
Cohesion: 0.07
Nodes (31): build, depends_on, interval, retries, test, depends_on, image, ports (+23 more)

### Community 2 - "with"
Cohesion: 0.08
Nodes (24): concurrency, cancel-in-progress, group, environment, if, runs-on, steps, jobs (+16 more)

### Community 3 - "environment"
Cohesion: 0.09
Nodes (24): build, container_name, env_file, environment, image, ports, volumes, context (+16 more)

### Community 4 - "services"
Cohesion: 0.09
Nodes (21): container_name, image, ports, name, container_name, depends_on, image, ports (+13 more)

### Community 5 - "backend"
Cohesion: 0.10
Nodes (20): build, container_name, depends_on, env_file, environment, image, ports, restart (+12 more)

### Community 6 - "postgres"
Cohesion: 0.11
Nodes (17): POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER, jobs, validate, name, on, env (+9 more)

### Community 7 - "environment"
Cohesion: 0.12
Nodes (17): build, depends_on, env_file, environment, postgres, redis, DATABASE_URL, GOOGLE_CLIENT_ID (+9 more)

### Community 8 - "postgres"
Cohesion: 0.15
Nodes (17): PGHOST, POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER, interval, retries, test, environment (+9 more)

### Community 9 - "migrator"
Cohesion: 0.12
Nodes (16): depends_on, mailpit, postgres, redis, PGHOST, condition, command, container_name (+8 more)

### Community 10 - "services"
Cohesion: 0.13
Nodes (14): container_name, ports, container_name, ports, container_name, container_name, ports, container_name (+6 more)

### Community 11 - "postgres"
Cohesion: 0.16
Nodes (14): interval, retries, test, container_name, env_file, healthcheck, image, ports (+6 more)

### Community 12 - "ngrok"
Cohesion: 0.18
Nodes (11): NGROK_AUTHTOKEN, NGROK_DOMAIN, command, container_name, depends_on, entrypoint, environment, image (+3 more)

### Community 13 - "nginx"
Cohesion: 0.20
Nodes (10): DOMAIN, command, container_name, depends_on, environment, image, ports, restart (+2 more)

### Community 14 - "pgadmin"
Cohesion: 0.22
Nodes (9): PGADMIN_DEFAULT_EMAIL, PGADMIN_DEFAULT_PASSWORD, container_name, environment, image, logging, ports, restart (+1 more)

### Community 15 - "frontend"
Cohesion: 0.25
Nodes (8): API_URL, CHOKIDAR_USEPOLLING, container_name, depends_on, environment, image, volumes, frontend

### Community 16 - "update.sh script"
Cohesion: 0.43
Nodes (5): backup-db.sh script, update.sh script, align(), pull(), step()

### Community 18 - "Agent de maintenance du serveur Augurion"
Cohesion: 0.33
Nodes (5): Agent de maintenance du serveur Augurion, Ce que tu peux faire (rien d'autre n'est autorisé), Déroulé d'une passe, Format d'un constat (fichier JSON passé à `api.sh add`), Règles

### Community 19 - "AGENTS.md — ia_agent / infra"
Cohesion: 0.33
Nodes (5): AGENTS.md — ia_agent / infra, Interfaces avec les autres dépôts, Rôle de ce dépôt, Stack et commandes, Travail dans ce dépôt

### Community 20 - "angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte)"
Cohesion: 0.40
Nodes (4): angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte), Connexion avec Google, Installer et mettre à jour (scripts tout-en-un, depuis `infra/`), Sécurité (anti-spam, anti-robot, accès admin)

### Community 21 - "migrate.sh"
Cohesion: 0.60
Nodes (4): marker(), PGPASSWORD, PSQL(), migrate.sh script

## Knowledge Gaps
- **2 isolated node(s):** `PGPASSWORD`, `PGPASSWORD`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 218 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `services` connect `services` to `environment`, `migrator`, `postgres`, `ngrok`, `frontend`?**
  _High betweenness centrality (0.056) - this node is a cross-community bridge._
- **What connects `PGPASSWORD`, `PGPASSWORD` to the rest of the system?**
  _2 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `options` be split into smaller, more focused modules?**
  _Cohesion score 0.05507246376811594 - nodes in this community are weakly interconnected._
- **Why does `services` connect `options` to `postgres`, `nginx`, `backend`, `pgadmin`?**
  _High betweenness centrality (0.054) - this node is a cross-community bridge._
- **Should `services` be split into smaller, more focused modules?**
  _Cohesion score 0.06854838709677419 - nodes in this community are weakly interconnected._
- **Why does `backend` connect `environment` to `migrator`, `services`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Should `with` be split into smaller, more focused modules?**
  _Cohesion score 0.08 - nodes in this community are weakly interconnected._