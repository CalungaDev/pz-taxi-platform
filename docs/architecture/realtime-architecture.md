# Realtime Architecture

## Eventos

- `ride:join`
- `ride:requested`
- `ride:accepted`
- `ride:cancelled`
- `ride:driver-arrived`
- `ride:started`
- `ride:completed`
- `driver:location:update`
- `driver:location:updated`

## Princípios

- WebSocket complementa a API REST; não substitui persistência.
- Toda mudança crítica de estado deve estar gravada no banco.
- Eventos em tempo real são optimização de UX, não fonte única da verdade.
