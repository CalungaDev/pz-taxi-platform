# Engineering Standards

## Qualidade

- TypeScript strict no backend.
- DTOs com validação.
- Prisma schema como contrato do banco.
- Regras de negócio no service, não no controller.
- Estados de corrida protegidos por transições explícitas.
- Commits convencionais.

## Código mobile

- Não usar valores de cor fora de tokens.
- Não criar estilos soltos por tela sem necessidade.
- Componentes do Design System devem ser reutilizados.
- Botões com chamada de rede devem bloquear duplo clique.

## APIs

- Versionamento `/api/v1`.
- Respostas previsíveis.
- Erros em linguagem clara.
- Swagger actualizado.

## Segurança

- Sem segredos no Git.
- Sem logs de tokens ou passwords.
- Sem credenciais de produção em `.env.example`.
