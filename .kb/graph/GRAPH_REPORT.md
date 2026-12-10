# Graph Report - infra  (2026-12-10)

## Corpus Check
- 100 files · ~28,939 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 7 file(s) not represented in the graph (top: (none) 5, .conf 2)

## Summary
- 273 nodes · 281 edges · 23 communities (18 shown, 5 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `331de10e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- services
- services
- environment
- services
- postgres
- environment
- with
- backend
- migrator
- postgres
- migrator
- postgres
- frontend
- ngrok
- update.ps1
- AGENTS.md — ia_agent / infra
- angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte)
- migrate.sh
- update.sh script
- install.ps1
- install.sh script
- check-sql.sh
- backup-db.sh

## God Nodes (most connected - your core abstractions)
1. `services` - 9 edges
2. `backend` - 9 edges
3. `ngrok` - 9 edges
4. `services` - 9 edges
5. `environment` - 9 edges
6. `migrator` - 8 edges
7. `environment` - 8 edges
8. `migrator` - 8 edges
9. `services` - 8 edges
10. `environment` - 8 edges

## Surprising Connections (you probably didn't know these)
- None detected - all connections are within the same source files.

## Import Cycles
- None detected.

## Communities (23 total, 5 thin omitted)

### Community 0 - "services"
Cohesion: 0.07
Nodes (31): build, depends_on, interval, retries, test, depends_on, image, ports (+23 more)

### Community 1 - "services"
Cohesion: 0.09
Nodes (21): name, container_name, depends_on, image, ports, volumes, container_name, env_file (+13 more)

### Community 2 - "environment"
Cohesion: 0.10
Nodes (20): build, container_name, env_file, environment, image, context, DATABASE_URL, GOOGLE_CLIENT_ID (+12 more)

### Community 3 - "services"
Cohesion: 0.11
Nodes (17): name, container_name, depends_on, image, ports, volumes, container_name, env_file (+9 more)

### Community 4 - "postgres"
Cohesion: 0.11
Nodes (17): POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER, jobs, validate, name, on, env (+9 more)

### Community 5 - "environment"
Cohesion: 0.12
Nodes (16): build, depends_on, env_file, environment, postgres, redis, DATABASE_URL, GOOGLE_CLIENT_ID (+8 more)

### Community 6 - "with"
Cohesion: 0.13
Nodes (14): runs-on, steps, jobs, deploy, name, on, push, tags (+6 more)

### Community 7 - "backend"
Cohesion: 0.14
Nodes (14): container_name, env_file, environment, image, ports, volumes, DATABASE_URL, GOOGLE_CLIENT_ID (+6 more)

### Community 8 - "migrator"
Cohesion: 0.14
Nodes (14): depends_on, postgres, redis, PGHOST, command, container_name, depends_on, env_file (+6 more)

### Community 9 - "postgres"
Cohesion: 0.16
Nodes (14): interval, retries, test, container_name, env_file, healthcheck, image, ports (+6 more)

### Community 10 - "migrator"
Cohesion: 0.14
Nodes (14): depends_on, postgres, redis, PGHOST, command, container_name, depends_on, env_file (+6 more)

### Community 11 - "postgres"
Cohesion: 0.18
Nodes (13): interval, retries, test, container_name, env_file, healthcheck, image, volumes (+5 more)

### Community 12 - "frontend"
Cohesion: 0.18
Nodes (12): build, context, target, API_URL, CHOKIDAR_USEPOLLING, build, container_name, depends_on (+4 more)

### Community 13 - "ngrok"
Cohesion: 0.18
Nodes (11): NGROK_AUTHTOKEN, NGROK_DOMAIN, command, container_name, depends_on, entrypoint, environment, image (+3 more)

### Community 15 - "AGENTS.md — ia_agent / infra"
Cohesion: 0.33
Nodes (5): AGENTS.md — ia_agent / infra, Interfaces avec les autres dépôts, Rôle de ce dépôt, Stack et commandes, Travail dans ce dépôt

### Community 16 - "angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte)"
Cohesion: 0.40
Nodes (4): angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte), Connexion avec Google, Installer et mettre à jour (scripts tout-en-un, depuis `infra/`), Sécurité (anti-spam, anti-robot, accès admin)

### Community 17 - "migrate.sh"
Cohesion: 0.60
Nodes (4): marker(), PGPASSWORD, PSQL(), migrate.sh script

### Community 18 - "update.sh script"
Cohesion: 0.70
Nodes (4): update.sh script, align(), pull(), step()

## Knowledge Gaps
- **2 isolated node(s):** `PGPASSWORD`, `PGPASSWORD`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 166 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `services` connect `services` to `backend`, `migrator`, `postgres`, `frontend`, `ngrok`?**
  _High betweenness centrality (0.075) - this node is a cross-community bridge._
- **What connects `PGPASSWORD`, `PGPASSWORD` to the rest of the system?**
  _2 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `services` be split into smaller, more focused modules?**
  _Cohesion score 0.06854838709677419 - nodes in this community are weakly interconnected._
- **Why does `services` connect `services` to `postgres`, `environment`, `migrator`?**
  _High betweenness centrality (0.051) - this node is a cross-community bridge._
- **Should `services` be split into smaller, more focused modules?**
  _Cohesion score 0.09090909090909091 - nodes in this community are weakly interconnected._
- **Why does `backend` connect `backend` to `migrator`, `services`, `frontend`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Should `environment` be split into smaller, more focused modules?**
  _Cohesion score 0.1 - nodes in this community are weakly interconnected._