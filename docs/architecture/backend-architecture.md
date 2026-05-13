# Backend Architecture

## Padrão

NestJS modular monolith com Fastify.

## Módulos

- Auth
- Users
- Drivers
- Vehicles
- Fleet futuro
- Rides
- Dispatch
- Pricing
- Locations
- Payments
- Ratings futuro
- Realtime
- Admin futuro

## Regras de domínio críticas

- Apenas motorista aprovado e online recebe corrida.
- Passageiro não pode ter duas corridas activas.
- Corridas possuem transições de estado explícitas.
- Pagamento pode estar em disputa mesmo com corrida concluída.
- Motorista externo futuro exige documentos e aprovação.
