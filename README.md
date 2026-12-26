# angemoniaque-infra — DEV et PROD indépendants (aucun Node sur l'hôte)
| | DEV (`-f docker-compose.dev.yml`) | PROD (`-f docker-compose.prod.yml`) |
|---|---|---|
| Projet / conteneurs | angemoniaque-dev / ange-dev-* | angemoniaque-prod / ange-prod-* |
| Jeu | http://localhost:8080 | http://localhost |
| PgAdmin / Postgres | 127.0.0.1:5051 / 127.0.0.1:5433 | 127.0.0.1:5050 / interne |
| Portainer | — | 127.0.0.1:9000 |
| Emails | Mailpit (faux SMTP) : boîte http://localhost:8025, rien ne part | SMTP réel (Hostinger, réglé dans .env) |
| Données | volume pgdata_dev | volume pgdata |
Ils peuvent tourner en même temps sans s'écraser. Commandes : voir Makefile.

Emails en dev : le compose de dev force `SMTP_HOST=mailpit` (il l'emporte sur `.env`) : même code d'envoi que la prod, mais tout email (activation, mot de passe oublié, liens envoyés par l'admin) arrive dans la boîte Mailpit http://localhost:8025, même si `.env` contient le SMTP de la prod. Les liens pointent vers http://localhost:8080.
PgAdmin, Portainer, Postgres et le back en direct n'écoutent que sur la machine (127.0.0.1) ; à distance : tunnel SSH, ex. `ssh -L 5050:127.0.0.1:5050 serveur` puis http://localhost:5050.

## Installer et mettre à jour (scripts tout-en-un, depuis `infra/`)
- **Première installation** : `./install.sh` (DEV) ou `./install.sh prod`. Vérifie Docker, clone `backend` et `frontend` à côté d'infra s'ils manquent, crée `.env` (JWT_SECRET aléatoire ; relisez les mots de passe), construit, démarre, joue les migrations et attend que le jeu réponde.
- **Après une modification** (front, back ou base) : `./update.sh` (DEV) ou `./update.sh prod`. `git pull` des trois dépôts, migrations manquantes, `npm install` si `package.json` a changé (DEV), redémarrage (DEV) ou reconstruction des images (PROD), puis affiche les dernières migrations. `--no-pull` : sans `git pull`.
- **Windows (PowerShell)** : `.\install.ps1` / `.\update.ps1` (mêmes étapes ; `.\install.ps1 prod`, `.\update.ps1 prod`, `.\update.ps1 -NoPull`). Scripts bloqués : une fois `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`. Les `.sh` sont pour Linux / macOS / Git Bash.
- Les deux se relancent sans risque : ni `.env` ni la base ne sont effacés.
- **Portainer et PgAdmin** (PROD) : mis à jour chaque dimanche par cron (`scripts/update-tools.sh`, à installer une fois avec `--install-cron`).

## Connexion avec Google
Variables d'environnement `GOOGLE_CLIENT_ID` et `GOOGLE_CLIENT_SECRET` : dans le fichier `.env` d'infra ou dans l'environnement du shell qui lance `docker compose` (le shell l'emporte) ; les trois fichiers compose les transmettent explicitement au back. Aussi :
- `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` : console Google Cloud > API et services > Identifiants > « ID client OAuth » (type application Web).
- `PUBLIC_URL` : adresse publique du site sans `/` final (ex. `https://jeu.exemple.fr`).
- Dans la console Google, URI de redirection autorisée : `${PUBLIC_URL}/api/auth/google/callback` (en dev : `http://localhost:8080/api/auth/google/callback`).

Sans ces deux clés, la connexion Google est **simulée** (email seulement, jamais pour le compte admin ni un compte à mot de passe) ; la prod la coupe (`GOOGLE_MOCK=0` dans `docker-compose.prod.yml`) : le bouton disparaît tant que les clés manquent.

## Sécurité (anti-spam, anti-robot, accès admin)
- `JWT_SECRET` (dans `.env`, 16 caractères minimum, jamais une valeur d'exemple) : sans lui, le back prend un secret aléatoire (sessions perdues au redémarrage) au lieu d'un secret connu.
- Compte admin : aucun compte ne devient admin en s'inscrivant (l'email n'est pas vérifié). Inscrivez-vous dans le jeu, puis sur le serveur : `make dev-admin EMAIL=vous@exemple.fr` (ou `make prod-admin …` ; sans make : `docker compose -f docker-compose.prod.yml exec backend node dist/scripts/makeAdmin.js vous@exemple.fr`). Les autres rôles se donnent ensuite dans l'admin. `ADMIN_EMAIL` ne sert plus qu'à refuser la connexion Google simulée pour cet email.
- Droits admin / modérateur relus en base à chaque requête (un compte rétrogradé perd l'accès immédiatement).
- Code de l'interface admin : paquet séparé (`/assets-admin/` en prod, `/src/admin/` en dev) servi par Nginx seulement si le back valide le cookie admin (`auth_request` → `/auth/admin-asset`).
- Limitation de débit (Redis) par IP (`X-Real-IP` posé par Nginx) et par compte : inscriptions, connexions (verrou de 15 min après 8 échecs sur un email), messages, forum. `RATE_LIMIT=0` la coupe (déconseillé).
- Inscription : mot de passe fort (12 caractères, 3 types, pas de mot courant ni de suite), champ piège, preuve de travail calculée par le navigateur (`POW_BITS`, 16 par défaut ; `BOT_CHECK=0` la coupe).
- Nginx (prod) : CSP, `X-Frame-Options DENY`, `nosniff`, `Referrer-Policy`, `Permissions-Policy`. Derrière un autre proxy (CDN, TLS), faites-lui transmettre l'IP réelle, sinon tous les visiteurs partagent la même limite.
