DEV  = docker compose -f docker-compose.dev.yml
PROD = docker compose -f docker-compose.prod.yml
init:       ; test -f .env || cp .env.example .env
dev-up: init   ; $(DEV) up -d --build
dev-down:   ; $(DEV) down
dev-reset:  ; $(DEV) down -v
dev-logs:   ; $(DEV) logs -f backend frontend
dev-deps:   ; $(DEV) exec backend npm install && $(DEV) exec frontend npm install
test-back:  ; docker build --target test ../backend
test-front: ; docker build --target test ../frontend
test-int:   ; $(DEV) exec -e ADMIN_EMAIL=admin-test@ange.local backend npx vitest run
# Premier administrateur (compte déjà inscrit dans le jeu) : make dev-admin EMAIL=vous@exemple.fr (prod-admin en production).
dev-admin:  ; $(DEV) exec backend npx tsx src/scripts/makeAdmin.ts $(EMAIL)
prod-admin: ; $(PROD) exec backend node dist/scripts/makeAdmin.js $(EMAIL)
psql-dev:   ; $(DEV) exec postgres sh -c 'psql -U $$POSTGRES_USER $$POSTGRES_DB'
prod-up: init  ; $(PROD) up -d --build
prod-down:  ; $(PROD) down
prod-logs:  ; $(PROD) logs -f backend frontend
# Rattrape les migrations manquantes sur le volume existant (service migrator idempotent).
dev-migrate:  ; $(DEV) up -d migrator
prod-migrate: ; $(PROD) up -d migrator
# Scripts tout-en-un : installation locale (1re fois) et mise à jour après modification du front, du back ou de la base.
install: ; ./install.sh dev
update:  ; ./update.sh dev
