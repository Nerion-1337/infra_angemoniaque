# Installation locale d'Angemoniaque sous Windows (PowerShell). Usage, depuis le dossier infra :
#   .\install.ps1          -> DEV  (http://localhost:8080, code monté, rechargement à chaud)
#   .\install.ps1 prod     -> PROD (http://localhost, images construites)
# Même rôle que install.sh : vérifie Docker, clone backend/frontend s'ils manquent, crée .env (JWT_SECRET aléatoire),
# construit et démarre, joue les migrations, attend que le jeu réponde. Sans risque à relancer (rien n'est effacé).
# Scripts bloqués ? Une fois : Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
param([ValidateSet('dev', 'prod')][string]$Mode = 'dev')
$ErrorActionPreference = 'Continue'   # pas 'Stop' : Windows PowerShell 5.1 ferait échouer un programme qui écrit sur stderr ; les échecs sont testés ($LASTEXITCODE) et levés par throw
Set-Location $PSScriptRoot
$File = "docker-compose.$Mode.yml"
$Url = if ($Mode -eq 'dev') { 'http://localhost:8080' } else { 'http://localhost' }
function Step($t) { Write-Host "`n==> $t" -ForegroundColor Yellow }
function Run { & $args[0] $args[1..($args.Count - 1)]; if ($LASTEXITCODE -ne 0) { throw "Échec ($LASTEXITCODE) : $($args -join ' ')" } }
function Dc { Run docker compose -f $File @args }

Step 'Vérification de Docker'
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw "Docker n'est pas installé : https://docs.docker.com/desktop/setup/install/windows-install/" }
docker compose version *> $null; if ($LASTEXITCODE -ne 0) { throw 'Docker Compose (v2, « docker compose ») est requis.' }
docker info *> $null; if ($LASTEXITCODE -ne 0) { throw 'Docker ne répond pas : démarrez Docker Desktop puis relancez.' }

Step 'Dépôts backend et frontend'
$origin = (git remote get-url origin 2>$null); $branch = (git rev-parse --abbrev-ref HEAD 2>$null); if (-not $branch) { $branch = 'main' }
foreach ($name in 'backend', 'frontend') {
  $dir = if ($name -eq 'backend' -and $env:BACKEND_PATH) { $env:BACKEND_PATH } elseif ($name -eq 'frontend' -and $env:FRONTEND_PATH) { $env:FRONTEND_PATH } else { "../$name" }
  if (Test-Path $dir) {   # même branche qu'infra, sinon un vieux back tournerait sur une base à jour
    $cur = git -C $dir rev-parse --abbrev-ref HEAD
    if ($cur -ne $branch) {
      Write-Host "$dir est sur « $cur », infra sur « $branch » : bascule."
      git -C $dir diff --quiet; $d1 = $LASTEXITCODE; git -C $dir diff --cached --quiet
      if ($d1 -ne 0 -or $LASTEXITCODE -ne 0) { throw "$dir a des modifications locales : committez-les ou git stash, puis relancez." }
      git -C $dir fetch origin | Out-Host; Run git -C $dir switch $branch; Run git -C $dir pull --ff-only
    } else { Write-Host "$dir : présent ($cur)" }
    continue
  }
  if (-not $origin) { throw "$dir manquant et pas de remote git pour le deviner : clonez-le à côté d'infra." }
  $u = $origin -replace 'infra_', "${name}_"
  Write-Host "Clonage de $u ($branch) dans $dir"
  git clone --branch $branch $u $dir; if ($LASTEXITCODE -ne 0) { Run git clone $u $dir }
}

Step 'Fichier .env'
if (Test-Path .env) { Write-Host '.env présent : conservé tel quel.' }
else {
  $bytes = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  $secret = -join ($bytes | ForEach-Object { $_.ToString('x2') })
  $text = (Get-Content .env.example -Raw -ErrorAction Stop) -replace '(?m)^JWT_SECRET=.*$', "JWT_SECRET=$secret"
  [IO.File]::WriteAllText((Join-Path $PWD '.env'), $text, (New-Object Text.UTF8Encoding $false))   # UTF-8 sans BOM (lu par Docker)
  Write-Host '.env créé depuis .env.example (JWT_SECRET aléatoire). Relisez-le : mots de passe Postgres / PgAdmin, ADMIN_EMAIL, Google (README).'
}

# Compte administrateur : demandé s'il n'est pas réglé (le compte inscrit avec cet email devient admin s'il n'y en a encore aucun).
if (-not (Select-String -Path .env -Pattern '^ADMIN_EMAIL=' -Quiet)) {
  $admin = Read-Host "Email du compte administrateur (celui avec lequel vous vous inscrivez ou êtes déjà inscrit)"
  if ($admin) { [IO.File]::AppendAllText((Join-Path $PWD '.env'), "`nADMIN_EMAIL=$admin`n", (New-Object Text.UTF8Encoding $false)); Write-Host 'ADMIN_EMAIL ajouté à .env.' }
}

Step "Construction et démarrage ($Mode)"
# Un seul migrateur à la fois : base d'abord, migrations, PUIS le reste (« up » relance le service migrator, qui ne trouve plus rien à faire).
Dc build
Dc up -d postgres redis
Dc run --rm migrator
Dc up -d

Step "Attente du jeu sur $Url"
for ($i = 0; $i -lt 60; $i++) {
  try { Invoke-WebRequest $Url -UseBasicParsing -TimeoutSec 3 -ErrorAction Stop | Out-Null; Write-Host "`nPrêt : $Url" -ForegroundColor Green; Dc ps; exit 0 } catch { Start-Sleep 3; Write-Host -NoNewline '.' }
}
Write-Host "`nLe jeu ne répond pas encore. Journaux : docker compose -f $File logs -f backend frontend"; exit 1
