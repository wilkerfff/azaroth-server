# Azaroth — servidor

MMORPG 2D baseado em [Kaetram](https://kaetram.com) (licenças MPL-2.0 + OPL,
créditos originais mantidos no cliente). Cliente em https://azaroth.vercel.app

Este é o repositório **mínimo** de deploy, feito para upload fácil pela
interface web do GitHub. São só 6 arquivos:

| Arquivo | O que é |
|---|---|
| `Dockerfile` | Build Node 20: extrai o zip, instala `uws` + `discord.js`, sobe o servidor |
| `render.yaml` | Blueprint do Render Free (Docker, região Virginia) |
| `entrypoint.sh` | Gera o `.env` das variáveis da plataforma; trava sem MongoDB |
| `azaroth-server-repo.zip` | Payload do servidor (código compilado, dados, `vendor/uws`) |
| `README.md` | Este arquivo |
| `.gitignore` | Ignora `.env`, `node_modules/` e logs |

## Deploy

1. Suba estes 6 arquivos na raiz do repositório `azaroth-server` no GitHub.
2. No Render: **New > Blueprint**, conecte o repositório.
3. Preencha no painel do Render (nunca neste repositório nem em chat):
   `MONGODB_HOST`, `MONGODB_USER`, `MONGODB_PASSWORD` (MongoDB Atlas Free)
   e `ADMIN_USERNAMES` (seu usuário no jogo).
4. Deploy. O servidor só sobe com `SKIP_DATABASE=false` e Mongo configurado —
   sem banco, qualquer senha entraria e o progresso não salvaria.

## Limitações do plano grátis

- Dorme após ~15 min sem jogadores; o primeiro acesso espera ~1 min.
- Região Virginia (não há São Paulo no Render Free): ping maior do Brasil.
- 512 MB de RAM: poucos jogadores simultâneos.
