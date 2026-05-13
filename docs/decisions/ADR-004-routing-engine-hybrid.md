# Routing híbrido

## Estado

Aceite

## Contexto

O PZ Táxi será lançado no mercado angolano, começando com frota própria controlada e necessidade de expansão futura.

## Decisão

Não depender exclusivamente de APIs pagas Google no backend. Usar PostGIS/OSRM/Valhalla e fallback Google cacheado.

## Consequências

- Reduz risco inicial.
- Mantém velocidade de entrega.
- Preserva caminho de evolução para produto robusto.
- Evita dependências caras ou complexidade prematura.
