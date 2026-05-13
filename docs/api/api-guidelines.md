# API Guidelines

## Prefixo

```text
/api/v1
```

## Erros

Erros devem ser explícitos e em português simples para o produto.

## Idempotência

Operações críticas, como pedir corrida, aceitar corrida, cancelar e concluir, devem prevenir duplicidade por regra de domínio.

## Endpoints core

```text
POST /auth/register
POST /auth/login
GET  /auth/me
POST /rides/estimate
POST /rides
GET  /rides/active
GET  /rides/history
PATCH /rides/:id/cancel
PATCH /rides/:id/accept
PATCH /rides/:id/arrived
PATCH /rides/:id/start
PATCH /rides/:id/complete
PATCH /drivers/availability
POST /locations/driver
```
