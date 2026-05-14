# PZ Taxi Mobile

Fundacao mobile do PZ Taxi (Sprint 4) com Design System v0.2 e autenticacao real contra backend.

## Stack

- Flutter + Dart
- Riverpod
- GoRouter
- Dio
- flutter_secure_storage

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
