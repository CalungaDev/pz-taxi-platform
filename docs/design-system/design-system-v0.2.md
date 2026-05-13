# PZ Táxi Design System v0.2

## Tokens oficiais

| Token | Valor | Uso |
|---|---|---|
| brand-primary | #FFCC00 | Identidade e CTA |
| brand-contrast | #111111 | Texto sobre amarelo |
| bg-main | #FFFFFF | Cards e inputs |
| bg-surface | #F8F9FA | Fundo suave |
| status-route | #00C853 | Origem, rota livre, confirmação |

## Regras

- Texto sobre amarelo deve ser preto.
- Fonte do sistema; sem fontes externas no MVP.
- Espaçamentos múltiplos de 8px.
- Card radius: 20px.
- Button radius: 12px.
- CTA mínimo: 54px de altura.
- Botão com chamada API entra em loading e bloqueia duplo clique.
- Google Maps padrão/vetorial; sem JSON customizado pago.
- Categorias usam SVG/ícone leve, sem imagens 3D pesadas.

## Componentes MVP

- `PzPrimaryButton`
- `PzSecondaryButton`
- `PzAddressInput`
- `PzRideCategoryCard`
- `PzDriverCard`
- `PzBottomSheet`
- `PzMapActionButton`
- `PzStatusBadge`
