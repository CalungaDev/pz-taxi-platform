# Segurança

## MVP

- JWT access/refresh.
- Password hash com bcrypt.
- Validação DTO com whitelist.
- Swagger apenas para desenvolvimento/piloto.
- Segredos fora do Git.
- CORS controlável por variável.

## Dados pessoais

O app lida com telefone, localização e histórico de corridas. O acesso deve ser limitado por role e logs devem ser preservados para auditoria.

## Pagamentos

Sem wallet, sem custódia e sem execução de pagamento no MVP.
