# Graph Report - infra  (2026-12-16)

## Corpus Check
- 111 files · ~31,659 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 7 file(s) not represented in the graph (top: (none) 5, .conf 2)

## Summary
- 344 nodes · 369 edges · 27 communities (19 shown, 8 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `13850ca1`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- options
- services
- services
- backend
- with
- migrator
- postgres
- environment
- migrator
- backend
- services
- ngrok
- postgres
- nginx
- update.sh script
- update.ps1
- Agent de maintenance du serveur Angemoniaque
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
1. `options` - 12 edges
2. `driver` - 10 edges
3. `services` - 10 edges
4. `backend` - 10 edges
5. `nginx` - 10 edges
6. `services` - 9 edges
7. `backend` - 9 edges
8. `ngrok` - 9 edges
9. `environment` - 9 edges
10. `migrator` - 8 edges

## Surprising Connections (you probably didn't know these)
- `update.sh script` --calls--> `backup-db.sh script`  [EXTRACTED]
  update.sh → scripts/backup-db.sh

## Import Cycles
- None detected.

## Communities (27 total, 8 thin omitted)

### Community 0 - "options"
Cohesion: 0.05
Nodes (48): logging, container_name, entrypoint, image, logging, restart, volumes, PGADMIN_DEFAULT_EMAIL (+40 more)

### Community 1 - "services"
Cohesion: 0.07
Nodes (31): build, depends_on, interval, retries, test, depends_on, image, ports (+23 more)

### Community 2 - "services"
Cohesion: 0.07
Nodes (31): interval, retries, test, name, container_name, depends_on, image, ports (+23 more)

### Community 3 - "backend"
Cohesion: 0.08
Nodes (26): build, container_name, env_file, environment, image, ports, volumes, context (+18 more)

### Community 4 - "with"
Cohesion: 0.08
Nodes (24): concurrency, cancel-in-progress, group, environment, if, runs-on, steps, jobs (+16 more)

### Community 5 - "migrator"
Cohesion: 0.12
Nodes (18): depends_on, postgres, redis, PGHOST, POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER, command (+10 more)

### Community 6 - "postgres"
Cohesion: 0.11
Nodes (17): POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER, jobs, validate, name, on, env (+9 more)

### Community 7 - "environment"
Cohesion: 0.12
Nodes (17): build, depends_on, env_file, environment, postgres, redis, DATABASE_URL, GOOGLE_CLIENT_ID (+9 more)

### Community 8 - "migrator"
Cohesion: 0.14
Nodes (14): depends_on, postgres, redis, PGHOST, command, container_name, depends_on, env_file (+6 more)

### Community 9 - "backend"
Cohesion: 0.14
Nodes (14): build, container_name, env_file, environment, image, ports, restart, context (+6 more)

### Community 10 - "services"
Cohesion: 0.17
Nodes (11): container_name, ports, container_name, container_name, ports, container_name, services, backend (+3 more)

### Community 11 - "ngrok"
Cohesion: 0.18
Nodes (11): NGROK_AUTHTOKEN, NGROK_DOMAIN, command, container_name, depends_on, entrypoint, environment, image (+3 more)

### Community 12 - "postgres"
Cohesion: 0.22
Nodes (11): interval, retries, test, container_name, healthcheck, image, logging, restart (+3 more)

### Community 13 - "nginx"
Cohesion: 0.20
Nodes (10): DOMAIN, command, container_name, depends_on, environment, image, ports, restart (+2 more)

### Community 14 - "update.sh script"
Cohesion: 0.43
Nodes (5): backup-db.sh script, update.sh script, align(), pull(), step()

### Community 16 - "Agent de maintenance du serveur Angemoniaque"
Cohesion: 0.33
Nodes (5): Agent de maintenance du serveur Angemoniaque, Ce que tu peux faire (rien d'autre n'est autorisé), Déroulé d'une passe, Format d'un constat (fichier JSON passé à `api.sh add`), Règles

### Community 17 - "AGENTS.md — ia_agent / infra"
Cohesion: 0.33
Nodes (5): AGENTS.md — ia_agent / infra, Interfaces avec les autres dépôts, Rôle de ce dépôt, Stack et commandes, Travail dans ce dépôt

### Community 18 - "angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte)"
Cohesion: 0.40
Nodes (4): angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte), Connexion avec Google, Installer et mettre à jour (scripts tout-en-un, depuis `infra/`), Sécurité (anti-spam, anti-robot, accès admin)

### Community 19 - "migrate.sh"
Cohesion: 0.60
Nodes (4): marker(), PGPASSWORD, PSQL(), migrate.sh script

## Knowledge Gaps
- **2 isolated node(s):** `PGPASSWORD`, `PGPASSWORD`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 206 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `services` connect `options` to `backend`, `nginx`, `postgres`, `migrator`?**
  _High betweenness centrality (0.059) - this node is a cross-community bridge._
- **What connects `PGPASSWORD`, `PGPASSWORD` to the rest of the system?**
  _2 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `options` be split into smaller, more focused modules?**
  _Cohesion score 0.05102040816326531 - nodes in this community are weakly interconnected._
- **Why does `services` connect `services` to `migrator`, `ngrok`, `backend`?**
  _High betweenness centrality (0.047) - this node is a cross-community bridge._
- **Should `services` be split into smaller, more focused modules?**
  _Cohesion score 0.06854838709677419 - nodes in this community are weakly interconnected._
- **Why does `backend` connect `backend` to `options`, `migrator`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Should `services` be split into smaller, more focused modules?**
  _Cohesion score 0.06854838709677419 - nodes in this community are weakly interconnected._