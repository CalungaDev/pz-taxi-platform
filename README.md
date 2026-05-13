# PZ Táxi Platform

Plataforma mobile-first de mobilidade urbana desenhada para o mercado angolano. O produto inicia como operação de frota própria controlada e evolui para um marketplace híbrido com motoristas externos verificados.

## Estado do projecto

Este repositório contém a base técnica oficial do MVP v0.1/v0.2 do PZ Táxi, estruturada como monorepo profissional:

- `apps/api`: backend NestJS + Fastify + Prisma
- `apps/mobile`: app Flutter mobile-first com Design System v0.2
- `apps/admin`: espaço reservado para painel administrativo web
- `docs`: documentação de arquitectura, APIs, banco de dados, design system, ADRs e produto
- `infra`: assets de infraestrutura local e deploy inicial
- `scripts`: scripts operacionais de desenvolvimento

## Stack oficial

| Camada | Tecnologia |
|---|---|
| Mobile | Flutter + Dart |
| State management | Riverpod |
| Navegação | GoRouter |
| HTTP | Dio |
| Mapas | Google Maps SDK padrão/vetorial no app |
| Rotas no backend | Orquestrador híbrido: PostGIS + OSRM/Valhalla + fallback Google |
| Backend | NestJS + Fastify + TypeScript |
| ORM | Prisma |
| Banco | PostgreSQL + PostGIS |
| Tempo real | Socket.IO + Redis |
| Push futuro | Firebase Cloud Messaging |
| Observabilidade | Sentry futuro + logs estruturados |
| DevOps | Docker Compose + GitHub Actions |

## Princípios do MVP

1. Frota própria primeiro, motoristas externos depois.
2. Numerário e transferência manual no MVP; sem wallet, sem gateway bancário, sem custódia de saldo.
3. Google Maps apenas como camada visual principal; inteligência operacional de rotas não depende exclusivamente da Google.
4. Design System optimizado para sol forte, Android médio/fraco e custo zero de renderização customizada de mapas.
5. Código modular, auditável, documentado e preparado para crescimento.

## Quick start

### 1. Variáveis de ambiente

```bash
cp .env.example .env
```

A API foi configurada para ler o `.env` da raiz do monorepo mesmo quando executada a partir de `apps/api`.

### 2. Subir infraestrutura local

```bash
docker compose up -d postgres redis
```

### 3. Backend

```bash
cd apps/api
npm install
npx prisma generate
npx prisma migrate dev
npm run seed
npm run start:dev
```

Swagger/API docs:

```text
http://localhost:3000/docs
```

### 4. Mobile

```bash
cd apps/mobile
flutter pub get
flutter run
```

## Estrutura

```text
pz-taxi-platform/
  apps/
    api/
    mobile/
    admin/
  docs/
    architecture/
    api/
    database/
    decisions/
    design-system/
    engineering/
    product/
  infra/
  scripts/
```

## Convenção de commits

Usar Conventional Commits:

```text
feat: add ride estimation endpoint
fix: prevent completed rides from being cancelled
docs: update routing strategy
refactor: isolate dispatch provider
test: add ride transition tests
chore: configure docker compose
```

## Branches

```text
main        -> código estável
develop     -> integração
feature/*   -> funcionalidades
fix/*       -> correcções
docs/*      -> documentação
release/*   -> preparação de versão
```

## Nota ética

Este projecto não usa assets, marca, imagens, textos proprietários ou código de terceiros como Yango, Uber, Bolt ou inDrive. Referências de mercado são usadas apenas como benchmark de produto e experiência.
