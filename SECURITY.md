# Segurança

## Dados sensíveis proibidos no Git

Nunca subir:

- `.env` real
- chaves Google/Firebase
- segredos JWT
- credenciais PostgreSQL reais
- certificados privados
- keystores Android/iOS

## Autorização

Todas as rotas protegidas devem validar JWT e role quando aplicável.

## Pagamentos MVP

O PZ Táxi MVP não guarda saldo, não executa pagamentos e não faz custódia de fundos. O sistema apenas regista método, referência e confirmação operacional de numerário ou transferência manual.

## Relato de vulnerabilidades

Reportar vulnerabilidades ao responsável técnico do projecto antes de abrir issue pública.
