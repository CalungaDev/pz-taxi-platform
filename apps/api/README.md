# PZ Taxi API

Backend do MVP PZ Taxi construido com NestJS + Fastify + Prisma.

## Requisitos

- Node.js 20+
- Docker Desktop
- PostgreSQL disponivel (via docker-compose)

## Setup rapido

```bash
cd apps/api
npm install
npx prisma generate
npx prisma migrate dev --name init
npm run start:dev
```

## Variaveis de ambiente

Use `../../.env` (raiz) ou `apps/api/.env`.

Campos minimos:

```env
PORT=3000
API_PREFIX=/api/v1
CORS_ORIGINS=http://localhost:3000,http://localhost:5173
DATABASE_URL=postgresql://pz_taxi:Kaylane@localhost:5433/pz_taxi?schema=public
JWT_ACCESS_SECRET=change_me_access_secret
JWT_ACCESS_EXPIRES_IN=15m
```

## Banco de dados

```bash
# na raiz do monorepo
docker compose up -d postgres

# no apps/api
npx prisma validate
npx prisma generate
npx prisma migrate dev --name init
```

## Swagger

Com a API em execucao:

```text
http://localhost:3000/docs
```

## Endpoints Sprint 1

```http
GET  /api/v1/health

POST /api/v1/auth/register
POST /api/v1/auth/login
GET  /api/v1/auth/me

GET  /api/v1/users/me
PATCH /api/v1/users/me
```

## Endpoints Sprint 2

```http
POST  /api/v1/drivers/profile
GET   /api/v1/drivers/me
PATCH /api/v1/drivers/availability

POST  /api/v1/vehicles
GET   /api/v1/vehicles
GET   /api/v1/vehicles/me
PATCH /api/v1/vehicles/:id
```

## Endpoints Sprint 3

```http
POST  /api/v1/rides/estimate
POST  /api/v1/rides
GET   /api/v1/rides/active
GET   /api/v1/rides/history
PATCH /api/v1/rides/:id/cancel
PATCH /api/v1/rides/:id/accept
PATCH /api/v1/rides/:id/arrived
PATCH /api/v1/rides/:id/start
PATCH /api/v1/rides/:id/complete
```

## Exemplos

### Register

```json
{
  "name": "Cliente Teste",
  "phone": "+244923000001",
  "email": "cliente@pztaxi.ao",
  "password": "12345678",
  "role": "PASSENGER"
}
```

### Login por telefone ou email

```json
{
  "identifier": "+244923000001",
  "password": "12345678"
}
```

Resposta esperada de auth:

```json
{
  "accessToken": "jwt_token",
  "user": {
    "id": "uuid",
    "name": "Cliente Teste",
    "phone": "+244923000001",
    "email": "cliente@pztaxi.ao",
    "role": "PASSENGER"
  }
}
```

## Regras de seguranca implementadas

- Password salva apenas como `passwordHash` com `bcrypt`.
- Rotas privadas exigem `Authorization: Bearer <token>`.
- DTO validation global com `ValidationPipe`.
- `passwordHash` nao e retornado em responses publicas.
- Roles disponiveis: `PASSENGER`, `DRIVER`, `ADMIN`, `DISPATCHER`.

## Notas de validacao Sprint 3

- Driver approval endpoint ainda nao faz parte do Sprint 3.
- Para validacao manual do fluxo de aceite de corrida, o `approvalStatus` do motorista pode ser atualizado diretamente no banco (ex.: Prisma Studio).
