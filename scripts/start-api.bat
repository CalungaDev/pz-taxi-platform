@echo off
setlocal enableextensions enabledelayedexpansion

set "MODE=dev"
set "SKIP_DOCKER=0"
set "SKIP_INSTALL=0"
set "NO_MIGRATE=0"

:parse_args
if "%~1"=="" goto args_done
if /i "%~1"=="--mode" (
  if "%~2"=="" (
    echo [ERRO] Falta valor para --mode. Use dev ou prod.
    exit /b 1
  )
  set "MODE=%~2"
  shift
  shift
  goto parse_args
)
if /i "%~1"=="--skip-docker" (
  set "SKIP_DOCKER=1"
  shift
  goto parse_args
)
if /i "%~1"=="--skip-install" (
  set "SKIP_INSTALL=1"
  shift
  goto parse_args
)
if /i "%~1"=="--no-migrate" (
  set "NO_MIGRATE=1"
  shift
  goto parse_args
)
echo [ERRO] Argumento invalido: %~1
exit /b 1

:args_done
if /i not "%MODE%"=="dev" if /i not "%MODE%"=="prod" (
  echo [ERRO] --mode deve ser dev ou prod.
  exit /b 1
)

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..") do set "ROOT_DIR=%%~fI"
set "API_DIR=%ROOT_DIR%\apps\api"
set "ENV_FILE=%ROOT_DIR%\.env"
set "ENV_EXAMPLE_FILE=%ROOT_DIR%\.env.example"

call :log_info "Preparacao do ambiente da API iniciada."

call :assert_command node "Instale Node.js 20+." || exit /b 1
call :assert_command npm "Instale o npm (normalmente junto com Node.js)." || exit /b 1
call :assert_command npx "Instale o npx (normalmente junto com Node.js)." || exit /b 1

call :ensure_env_file || exit /b 1

if "%SKIP_DOCKER%"=="0" (
  call :assert_command docker "Instale Docker Desktop e garanta que o daemon esta ativo." || exit /b 1
  call :start_infrastructure || exit /b 1
) else (
  call :log_info "Bootstrap Docker ignorado por flag."
)

call :ensure_dependencies || exit /b 1
call :initialize_prisma || exit /b 1

call :log_ok "Ambiente pronto. A iniciar API..."
call :start_api
exit /b %errorlevel%

:assert_command
where %~1 >nul 2>nul
if errorlevel 1 (
  echo [ERRO] Comando '%~1' nao encontrado. %~2
  exit /b 1
)
exit /b 0

:ensure_env_file
if exist "%ENV_FILE%" (
  call :log_ok "Arquivo .env encontrado na raiz."
  exit /b 0
)
if not exist "%ENV_EXAMPLE_FILE%" (
  echo [ERRO] Arquivo .env.example nao encontrado. Nao foi possivel criar o .env.
  exit /b 1
)
copy /y "%ENV_EXAMPLE_FILE%" "%ENV_FILE%" >nul
if errorlevel 1 (
  echo [ERRO] Falha ao criar o arquivo .env.
  exit /b 1
)
call :log_info "Arquivo .env criado automaticamente a partir de .env.example."
exit /b 0

:start_infrastructure
call :log_info "A subir Postgres e Redis via Docker Compose..."
pushd "%ROOT_DIR%" || exit /b 1
docker compose up -d postgres redis
if errorlevel 1 (
  popd
  echo [ERRO] Falha ao subir os servicos Docker.
  exit /b 1
)
popd

call :wait_service_healthy pz-taxi-postgres || exit /b 1
call :wait_service_healthy pz-taxi-redis || exit /b 1
exit /b 0

:wait_service_healthy
set "SERVICE_NAME=%~1"
set /a ATTEMPT=1
:wait_loop
if !ATTEMPT! GTR 30 (
  echo [ERRO] Servico '!SERVICE_NAME!' nao ficou saudavel no tempo esperado.
  exit /b 1
)

for /f "usebackq delims=" %%H in (`docker inspect --format "{{if .State.Health}}{{.State.Health.Status}}{{else}}unknown{{end}}" !SERVICE_NAME! 2^>nul`) do set "HEALTH=%%H"
if /i "!HEALTH!"=="healthy" (
  call :log_ok "Servico '!SERVICE_NAME!' esta saudavel."
  exit /b 0
)

timeout /t 2 /nobreak >nul
set /a ATTEMPT+=1
set "HEALTH="
goto wait_loop

:ensure_dependencies
if "%SKIP_INSTALL%"=="1" (
  call :log_info "Instalacao de dependencias ignorada por flag."
  exit /b 0
)
call :log_info "A instalar dependencias da API..."
pushd "%API_DIR%" || exit /b 1
npm install
if errorlevel 1 (
  popd
  echo [ERRO] Falha ao instalar dependencias.
  exit /b 1
)
popd
call :log_ok "Dependencias instaladas."
exit /b 0

:initialize_prisma
pushd "%API_DIR%" || exit /b 1
call :log_info "A gerar cliente Prisma..."
npx prisma generate
if errorlevel 1 (
  popd
  echo [ERRO] Falha no prisma generate.
  exit /b 1
)

if "%NO_MIGRATE%"=="0" (
  call :log_info "A aplicar migracoes Prisma (migrate dev)..."
  npx prisma migrate dev
  if errorlevel 1 (
    popd
    echo [ERRO] Falha ao aplicar migracoes Prisma.
    exit /b 1
  )
  call :log_ok "Migracoes aplicadas."
) else (
  call :log_info "Migracoes ignoradas por flag."
)
popd
exit /b 0

:start_api
pushd "%API_DIR%" || exit /b 1
if /i "%MODE%"=="prod" (
  call :log_info "A compilar e iniciar API em modo producao..."
  npm run build
  if errorlevel 1 (
    popd
    echo [ERRO] Falha no build da API.
    exit /b 1
  )
  npm run start
  set "EXIT_CODE=%errorlevel%"
  popd
  exit /b %EXIT_CODE%
)

call :log_info "A iniciar API em modo desenvolvimento..."
npm run start:dev
set "EXIT_CODE=%errorlevel%"
popd
exit /b %EXIT_CODE%

:log_info
echo [INFO] %~1
exit /b 0

:log_ok
echo [OK] %~1
exit /b 0
