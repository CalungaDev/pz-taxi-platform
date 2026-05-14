# PZ Taxi Mobile

Fundacao mobile do PZ Taxi com Design System v0.2, autenticacao real e Passenger Home com mapa (Sprint 5).

## Stack

- Flutter + Dart
- Riverpod
- GoRouter
- Dio
- flutter_secure_storage
- flutter_map (OpenStreetMap)
- latlong2
- geolocator

## Execucao

```bash
cd apps/mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
```

Para dispositivo fisico:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:3000/api/v1
```

## Rotas Sprint 4

- `/splash`
- `/login`
- `/choose-role`
- `/register`
- `/passenger/home`
- `/driver/home`
- `/profile`

## Sprint 5: Passenger Home + Zero-Billing Map Foundation + Ride Entry Flow

Incluido no Sprint 5:

- Mapa OpenStreetMap via `flutter_map` na `PassengerHomeScreen`
- Permissao e leitura de localizacao actual
- Botao de recentralizar mapa
- Bottom sheet "Para onde vais?" com destinos populares
- Marcador de origem e destino
- Polyline directa visual entre origem e destino
- Categorias `ECONOMY` e `COMFORT`
- Integracao com `POST /rides/estimate`
- Loading e estados de erro amigaveis durante estimativa

Fora de escopo no Sprint 5:

- `POST /rides` (confirmacao final de corrida)
- tracking em tempo real
- Places autocomplete pago
- Directions API

## Decisao tecnica do Sprint 5

- Mapa temporario sem billing com OpenStreetMap (`flutter_map`)
- Sem API key de mapas neste sprint
- Logica de estimativa permanece no backend (`POST /rides/estimate`)
- Google Maps pode voltar em sprint futuro, se necessario

## Fluxo de autenticacao

1. Splash tenta restaurar sessao com token salvo.
2. Sem token ou token invalido: vai para Login.
3. Login/Register chamam backend (`/auth/login`, `/auth/register`).
4. Token salvo em `flutter_secure_storage`.
5. Redirecionamento por role:
   - PASSENGER -> Passenger Home
   - DRIVER -> Driver Home
   - ADMIN/DISPATCHER -> Profile (mensagem de painel administrativo)
6. Logout remove token e volta ao Login.

## Nota de ambiente

Backend deve estar ativo em `http://localhost:3000` (ou IP correspondente) com prefixo `/api/v1`.

## Fluxo manual Sprint 5

1. Login como PASSENGER.
2. Aceitar permissao de localizacao.
3. Tocar em `Para onde vais?` e seleccionar destino popular.
4. Ver marcador de origem, destino e polyline directa.
5. Alternar entre `Economy` e `Comfort` para recalcular estimativa.

## Checklist de validacao

Antes do billing:

- `flutter pub get`
- `flutter analyze`
- app compila
- auth/login/logout continuam funcionais
- PassengerHome abre sem crash
- chamada `/rides/estimate` funciona

Depois do billing:

- mapa renderiza no Android
- localizacao actual aparece no mapa
- recentralizacao funciona
- marcador de origem e destino aparecem
- polyline visual aparece
