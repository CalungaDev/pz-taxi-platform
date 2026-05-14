param(
  [ValidateSet("dev", "prod")]
  [string]$Mode = "dev",
  [switch]$SkipDocker,
  [switch]$SkipInstall,
  [switch]$NoMigrate
)

$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$ApiDir = Join-Path $RootDir "apps/api"
$EnvFile = Join-Path $RootDir ".env"
$EnvExampleFile = Join-Path $RootDir ".env.example"

function Write-Info {
  param([string]$Message)
  Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Ok {
  param([string]$Message)
  Write-Host "[OK] $Message" -ForegroundColor Green
}

function Assert-Command {
  param(
    [string]$Name,
    [string]$InstallHint
  )

  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "Comando '$Name' nao encontrado. $InstallHint"
  }
}

function Ensure-EnvFile {
  if (Test-Path $EnvFile) {
    Write-Ok "Arquivo .env encontrado na raiz."
    return
  }

  if (-not (Test-Path $EnvExampleFile)) {
    throw "Arquivo .env.example nao encontrado. Nao foi possivel criar o .env."
  }

  Copy-Item -Path $EnvExampleFile -Destination $EnvFile
  Write-Info "Arquivo .env criado automaticamente a partir de .env.example."
}

function Wait-ServiceHealthy {
  param(
    [string]$ServiceName,
    [int]$MaxAttempts = 30
  )

  for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
    $healthStatus = docker inspect --format "{{if .State.Health}}{{.State.Health.Status}}{{else}}unknown{{end}}" $ServiceName 2>$null

    if ($LASTEXITCODE -eq 0 -and $healthStatus -eq "healthy") {
      Write-Ok "Servico '$ServiceName' esta saudavel."
      return
    }

    Start-Sleep -Seconds 2
  }

  throw "Servico '$ServiceName' nao ficou saudavel no tempo esperado."
}

function Start-Infrastructure {
  Write-Info "A subir Postgres e Redis via Docker Compose..."
  Push-Location $RootDir
  try {
    docker compose up -d postgres redis | Out-Host
  }
  finally {
    Pop-Location
  }

  Wait-ServiceHealthy -ServiceName "pz-taxi-postgres"
  Wait-ServiceHealthy -ServiceName "pz-taxi-redis"
}

function Ensure-Dependencies {
  $NodeModulesPath = Join-Path $ApiDir "node_modules"

  if ((Test-Path $NodeModulesPath) -and $SkipInstall) {
    Write-Info "Instalacao de dependencias ignorada por flag."
    return
  }

  if (-not (Test-Path $NodeModulesPath) -or -not $SkipInstall) {
    Write-Info "A instalar dependencias da API..."
    Push-Location $ApiDir
    try {
      npm install | Out-Host
    }
    finally {
      Pop-Location
    }
    Write-Ok "Dependencias instaladas."
  }
}

function Initialize-Prisma {
  Push-Location $ApiDir
  try {
    Write-Info "A gerar cliente Prisma..."
    npx prisma generate | Out-Host

    if (-not $NoMigrate) {
      Write-Info "A aplicar migracoes Prisma (migrate dev)..."
      npx prisma migrate dev | Out-Host
      Write-Ok "Migracoes aplicadas."
    }
    else {
      Write-Info "Migracoes ignoradas por flag."
    }
  }
  finally {
    Pop-Location
  }
}

function Start-Api {
  Push-Location $ApiDir
  try {
    if ($Mode -eq "prod") {
      Write-Info "A compilar e iniciar API em modo producao..."
      npm run build | Out-Host
      npm run start | Out-Host
      return
    }

    Write-Info "A iniciar API em modo desenvolvimento..."
    npm run start:dev | Out-Host
  }
  finally {
    Pop-Location
  }
}

Write-Info "Preparacao do ambiente da API iniciada."
Assert-Command -Name "node" -InstallHint "Instale Node.js 20+."
Assert-Command -Name "npm" -InstallHint "Instale o npm (normalmente junto com Node.js)."
Assert-Command -Name "npx" -InstallHint "Instale o npx (normalmente junto com Node.js)."

Ensure-EnvFile

if (-not $SkipDocker) {
  Assert-Command -Name "docker" -InstallHint "Instale Docker Desktop e garanta que o daemon esta ativo."
  Start-Infrastructure
}
else {
  Write-Info "Bootstrap Docker ignorado por flag."
}

Ensure-Dependencies
Initialize-Prisma

Write-Ok "Ambiente pronto. A iniciar API..."
Start-Api
