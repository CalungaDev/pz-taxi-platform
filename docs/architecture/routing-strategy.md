# Estratégia híbrida de mapas e rotas

## Decisão

O PZ Táxi usa Google Maps SDK padrão/vetorial no app para visualização e tráfego visual, mas não depende exclusivamente de APIs pagas da Google para inteligência operacional no backend.

## Camadas

1. App: Google Maps padrão, tráfego activo, sem JSON customizado pago.
2. Backend: Routing Orchestrator.
3. Estimativa barata: Haversine/PostGIS.
4. Rota operacional: OSRM/Valhalla.
5. Fallback premium: Google Routes API cacheada e controlada.

## Dispatch

```text
Pedido -> Redis/PostGIS motoristas online -> top candidatos -> OSRM/Valhalla -> fallback Google se necessário -> atribuição
```

## Cache

- Rotas normais: 10 a 30 minutos.
- ETA com tráfego: 2 a 5 minutos.
- Motoristas online: 15 a 30 segundos.
