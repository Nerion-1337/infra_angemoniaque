# Mise à jour sous Windows (PowerShell) après une modification du front, du back ou de la base. Depuis le dossier infra :
#   .\update.ps1             -> DEV  : git pull, migrations, npm install si les dépendances ont changé, redémarrage
#   .\update.ps1 prod        -> PROD : idem, puis reconstruction des images du back et du front
#   .\update.ps1 -NoPull     -> sans git pull (code déjà à jour ou modifié à la main)
# Même rôle que update.sh. Sans risque à relancer : migrations déjà jouées sautées, rien n'est effacé.
param([ValidateSet('dev', 'prod')][string]$Mode = 'dev', [switch]$NoPull)
$ErrorActionPreference = 'Continue'   # pas 'Stop' : Windows PowerShell 5.1 ferait échouer un programme qui écrit sur stderr ; les échecs sont testés ($LASTEXITCODE) et levés par throw
Set-Location $PSScriptRoot
$File = "docker-compose.$Mode.yml"
$Back = if ($env:BACKEND_PATH) { $env:BACKEND_PATH } else { '../backend' }
$Front = if ($env:FRONTEND_PATH) { $env:FRONTEND_PATH } else { '../frontend' }
function Step($t) { Write-Host "`n==> $t" -ForegroundColor Yellow }
function Run { & $args[0] $args[1..($args.Count - 1)]; if ($LASTEXITCODE -ne 0) { throw "Échec ($LASTEXITCODE) : $($args -join ' ')" } }
function Dc { Run docker compose -f $File @args }
if (-not (Test-Path .env)) { throw '.env manquant : lancez d''abord .\install.ps1' }

# git pull d'un dépôt ; renvoie $true si package.json / package-lock.json ont changé.
function Pull($dir) {
  $before = git -C $dir rev-parse HEAD
  git -C $dir pull --ff-only | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "$dir : pull impossible (modifications locales ou branches divergées) — à régler à la main." }
  git -C $dir diff --quiet $before HEAD -- package.json package-lock.json
  return ($LASTEXITCODE -ne 0)
}
# Les trois dépôts doivent être sur la MÊME branche qu'infra (sinon un vieux back tourne sur une base à jour).
# Renvoie l'ancien commit si on a basculé (pour comparer les dépendances), sinon $null.
function Align($dir, $branch) {
  $cur = git -C $dir rev-parse --abbrev-ref HEAD
  if ($cur -eq $branch) { return $null }
  Write-Host "$dir est sur « $cur », infra sur « $branch » : bascule sur « $branch »."
  git -C $dir diff --quiet; $d1 = $LASTEXITCODE; git -C $dir diff --cached --quiet
  if ($d1 -ne 0 -or $LASTEXITCODE -ne 0) { throw "$dir a des modifications locales : committez-les ou mettez-les de côté (git stash), puis relancez." }
  $old = git -C $dir rev-parse HEAD
  git -C $dir fetch origin | Out-Host; git -C $dir switch $branch | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "$dir : impossible de passer sur la branche $branch." }
  return $old
}
function DepsChanged($dir, $from) { git -C $dir diff --quiet $from HEAD -- package.json package-lock.json; return ($LASTEXITCODE -ne 0) }
$npmBack = $false; $npmFront = $false
if (-not $NoPull) {
  Step 'Récupération du code (git pull)'
  if (-not $env:INFRA_PULLED) {   # infra d'abord : si ce script change, on relance la nouvelle version
    $before = git rev-parse HEAD; Pull . | Out-Null
    if ($before -ne (git rev-parse HEAD)) { Write-Host 'infra mis à jour : relance du script'; $env:INFRA_PULLED = '1'; & $PSCommandPath -Mode $Mode; exit $LASTEXITCODE }
  }
  $branch = git rev-parse --abbrev-ref HEAD; $b0 = Align $Back $branch; $f0 = Align $Front $branch
  $npmBack = (Pull $Back) -or ($b0 -and (DepsChanged $Back $b0)); $npmFront = (Pull $Front) -or ($f0 -and (DepsChanged $Front $f0))
}
$env:INFRA_PULLED = $null

Step 'Base de données : migrations manquantes'
Dc up -d postgres redis
Dc run --rm migrator

if ($Mode -eq 'dev') {
  # Les node_modules vivent dans des volumes : à réinstaller quand les dépendances changent.
  if ($npmBack) { Step 'Nouvelles dépendances du back'; Dc run --rm --no-deps backend npm install }
  if ($npmFront) { Step 'Nouvelles dépendances du front'; Dc run --rm --no-deps frontend npm install }
  Step 'Redémarrage du back et du front'
  Dc up -d
  Dc restart backend frontend nginx   # nginx : relit sa configuration (montée en lecture seule)
} else {
  Step 'Reconstruction des images et redémarrage'
  Dc up -d --build backend frontend nginx
  Dc restart nginx   # relit sa configuration (montée en lecture seule)
}

Step 'Dernières migrations jouées'
# Pas de guillemets doubles dans l'argument (Windows PowerShell 5.1 les retire en appelant un programme).
Dc exec -T postgres sh -c 'psql -U $POSTGRES_USER $POSTGRES_DB -c ''SELECT name, applied_at FROM game_schema.schema_migrations ORDER BY name DESC LIMIT 5'''
Dc ps
Write-Host "`nMise à jour terminée ($Mode)." -ForegroundColor Green
