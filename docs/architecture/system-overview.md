# Arquitectura geral

```text
Flutter App
  ├── Passageiro
  ├── Motorista
  └── Design System v0.2

NestJS API
  ├── Auth
  ├── Users
  ├── Drivers
  ├── Vehicles
  ├── Rides
  ├── Pricing
  ├── Payments
  ├── Dispatch
  ├── Locations
  └── Realtime

Data Layer
  ├── PostgreSQL + PostGIS
  └── Redis
```

## Princípio arquitectural

O backend começa como modular monolith. Cada domínio tem módulo próprio e pode ser extraído no futuro caso a escala justifique.
