#!/usr/bin/env bash
set -euo pipefail

MODE="dev"
SKIP_DOCKER="false"
SKIP_INSTALL="false"
NO_MIGRATE="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode)
      MODE="${2:-dev}"
      shift 2
      ;;
    --skip-docker)
      SKIP_DOCKER="true"
      shift
      ;;
    --skip-install)
      SKIP_INSTALL="true"
      shift
      ;;
    --no-migrate)
      NO_MIGRATE="true"
      shift
      ;;
    *)
      echo "[ERRO] Argumento invalido: $1"
      exit 1
      ;;
  esac
done

if [[ "$MODE" != "dev" && "$MODE" != "prod" ]]; then
  echo "[ERRO] --mode deve ser 'dev' ou 'prod'."
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
API_DIR="$ROOT_DIR/apps/api"
ENV_FILE="$ROOT_DIR/.env"
ENV_EXAMPLE_FILE="$ROOT_DIR/.env.example"

log_info() {
  echo "[INFO] $1"
}

log_ok() {
  echo "[OK] $1"
}

assert_command() {
  local name="$1"
  local hint="$2"
  if ! command -v "$name" >/dev/null 2>&1; then
    echo "[ERRO] Comando '$name' nao encontrado. $hint"
    exit 1
  fi
}

ensure_env_file() {
  if [[ -f "$ENV_FILE" ]]; then
    log_ok "Arquivo .env encontrado na raiz."
    return
  fi

  if [[ ! -f "$ENV_EXAMPLE_FILE" ]]; then
    echo "[ERRO] Arquivo .env.example nao encontrado. Nao foi possivel criar o .env."
    exit 1
  fi

  cp "$ENV_EXAMPLE_FILE" "$ENV_FILE"
  log_info "Arquivo .env criado automaticamente a partir de .env.example."
}

wait_service_healthy() {
  local service_name="$1"
  local max_attempts="${2:-30}"
  local attempt=1

  while [[ $attempt -le $max_attempts ]]; do
    local health
    health="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}unknown{{end}}' "$service_name" 2>/dev/null || true)"
    if [[ "$health" == "healthy" ]]; then
      log_ok "Servico '$service_name' esta saudavel."
      return
    fi
    sleep 2
    attempt=$((attempt + 1))
  done

  echo "[ERRO] Servico '$service_name' nao ficou saudavel no tempo esperado."
  exit 1
}

start_infrastructure() {
  log_info "A subir Postgres e Redis via Docker Compose..."
  (
    cd "$ROOT_DIR"
    docker compose up -d postgres redis
  )
  wait_service_healthy "pz-taxi-postgres"
  wait_service_healthy "pz-taxi-redis"
}

ensure_dependencies() {
  if [[ "$SKIP_INSTALL" == "true" ]]; then
    log_info "Instalacao de dependencias ignorada por flag."
    return
  fi

  log_info "A instalar dependencias da API..."
  (
    cd "$API_DIR"
    npm install
  )
  log_ok "Dependencias instaladas."
}

initialize_prisma() {
  (
    cd "$API_DIR"
    log_info "A gerar cliente Prisma..."
    npx prisma generate

    if [[ "$NO_MIGRATE" == "false" ]]; then
      log_info "A aplicar migracoes Prisma (migrate dev)..."
      npx prisma migrate dev
      log_ok "Migracoes aplicadas."
    else
      log_info "Migracoes ignoradas por flag."
    fi
  )
}

start_api() {
  (
    cd "$API_DIR"
    if [[ "$MODE" == "prod" ]]; then
      log_info "A compilar e iniciar API em modo producao..."
      npm run build
      npm run start
      return
    fi

    log_info "A iniciar API em modo desenvolvimento..."
    npm run start:dev
  )
}

log_info "Preparacao do ambiente da API iniciada."
assert_command "node" "Instale Node.js 20+."
assert_command "npm" "Instale o npm (normalmente junto com Node.js)."
assert_command "npx" "Instale o npx (normalmente junto com Node.js)."

ensure_env_file

if [[ "$SKIP_DOCKER" == "false" ]]; then
  assert_command "docker" "Instale Docker Desktop e garanta que o daemon esta ativo."
  start_infrastructure
else
  log_info "Bootstrap Docker ignorado por flag."
fi

ensure_dependencies
initialize_prisma

log_ok "Ambiente pronto. A iniciar API..."
start_api
