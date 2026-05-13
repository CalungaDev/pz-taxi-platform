# Modelo de dados

## Principais entidades

- `users`
- `drivers`
- `vehicles`
- `rides`
- `ride_locations`
- `ride_events`
- `payments`
- `ratings`
- `pricing_rules`
- `popular_places`

## Princípios

- `drivers.driver_type` prepara frota própria, externos e parceiros.
- `vehicles.ownership_type` diferencia viaturas da empresa e de terceiros.
- `rides.status` é a fonte de verdade operacional.
- `ride_events` garante auditoria de cada transição.
- `payments` regista numerário e transferência manual sem custodiar saldo.
