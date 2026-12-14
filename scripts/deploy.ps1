# deploy.ps1
# Haalt nieuwe commits van GitHub op en rolt ze uit met Docker Compose.
# Windows Taakplanner voert dit script elke 5 minuten uit.

# Ga naar de projectmap (de map boven de map scripts)
Set-Location (Split-Path $PSScriptRoot -Parent)

$log   = "deploy.log"        # wat er gebeurd is (staat in .gitignore via *.log)
$state = ".laatste-deploy"   # welke commit laatst uitgerold is

function Log($tekst) {
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $tekst" | Add-Content $log
}

# 1. Nieuwe commits van GitHub ophalen
git fetch --quiet origin main
if ($LASTEXITCODE -ne 0) { Log "FOUT: git fetch mislukt (geen internet?)"; exit 1 }

# 2. Staat GitHub verder dan mijn laptop? Dan de nieuwe commits binnenhalen.
$achter = git rev-list --count HEAD..origin/main
if ([int]$achter -gt 0) {
    Log "$achter nieuwe commit(s) op GitHub: git pull"
    git pull --ff-only --quiet origin main
    if ($LASTEXITCODE -ne 0) { Log "FOUT: git pull mislukt (lokale wijzigingen?)"; exit 1 }
}

# 3. Is deze versie al uitgerold? Dan is er niets te doen.
$nu = git rev-parse HEAD
$vorige = ""
if (Test-Path $state) { $vorige = (Get-Content $state -Raw).Trim() }
if ($nu -eq $vorige) { exit 0 }

# 4. Nieuwe versie uitrollen
Log "Uitrollen van commit $nu"
docker compose up -d --build 2>&1 | Add-Content $log
if ($LASTEXITCODE -ne 0) { Log "FOUT: docker compose mislukt (draait Docker Desktop?)"; exit 1 }

Set-Content $state $nu
Log "Klaar"