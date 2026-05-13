# PZ Táxi API

Backend oficial do MVP PZ Táxi.

## Stack

- NestJS
- Fastify
- Prisma
- PostgreSQL/PostGIS
- Redis
- Socket.IO
- Swagger

## Comandos

```bash
npm install
npx prisma generate
npx prisma migrate dev
npm run seed
npm run start:dev
```

## Swagger

```text
GET /docs
```

## Prefixo API

```text
/api/v1
```

## Módulos implementados/base

- Auth
- Users
- Drivers
- Vehicles
- Rides
- Pricing
- Payments
- Dispatch
- Locations
- Realtime
- Health
