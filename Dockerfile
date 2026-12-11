# Azaroth — servidor MMORPG 2D baseado em Kaetram (MPL-2.0 + OPL, créditos mantidos)
# Repositório MÍNIMO para upload fácil pela interface web do GitHub:
# o código/dados do servidor vão dentro de azaroth-server-repo.zip (124 arquivos)
# e são extraídos aqui, dentro da imagem, durante o build no Render.
#
# Node 20 FIXO: o binário nativo uws vendado só existe até ABI 115 (Node 20).
FROM node:20-slim

WORKDIR /app

# unzip não vem na imagem slim; instala só para extrair o payload e limpa o apt
RUN apt-get update \
 && apt-get install -y --no-install-recommends unzip \
 && rm -rf /var/lib/apt/lists/*

# Payload do servidor + entrypoint (cópia da raiz sobrescreve a do zip,
# garantindo a trava de segurança mais recente)
COPY azaroth-server-repo.zip /tmp/azaroth-server-repo.zip
COPY entrypoint.sh /tmp/entrypoint.sh

# Extrai: o zip tem uma pasta raiz azaroth-server-repo/ — o conteúdo dela
# (packages/, vendor/, package.json, .env.defaults) vai para /app
RUN unzip -q /tmp/azaroth-server-repo.zip -d /tmp/extract \
 && cp -a /tmp/extract/azaroth-server-repo/. /app/ \
 && cp /tmp/entrypoint.sh /app/entrypoint.sh \
 && chmod +x /app/entrypoint.sh \
 && rm -rf /tmp/extract /tmp/azaroth-server-repo.zip /tmp/entrypoint.sh \
 && test -f /app/packages/server/dist/main.js \
 && test -f /app/packages/server/data/map/world.json \
 && test -f /app/vendor/uws/uws_linux_x64_115.node \
 && test -f /app/package.json

# Externos do bundle esbuild: uws (vendado, file:./vendor/uws) + discord.js
# (declarados no package.json que veio dentro do zip)
RUN npm install --omit=dev --no-audit --no-fund \
 && rm -f /app/packages/server/dist/main.js.map

# Render injeta PORT; o entrypoint usa ${PORT:-9001} e gera o .env a partir
# das variáveis da plataforma. Trava de segurança no entrypoint: sem
# SKIP_DATABASE=false + MongoDB configurado, o servidor NÃO sobe.
EXPOSE 9001

# cwd precisa ser packages/server: config.ts lê ../../.env e os dados são relativos
WORKDIR /app/packages/server
CMD ["/app/entrypoint.sh"]
