#!/usr/bin/env bash
# Azaroth — entrypoint Render/Railway.
# O config.ts do Kaetram lê ../../.env, mas variáveis reais de ambiente da
# plataforma têm prioridade (overlay no config.ts). Segredos NUNCA são
# escritos no .env gerado: senha com aspas/$/caractere especial corromperia
# o arquivo. Aqui só vão valores não-secretos e defaults.
set -euo pipefail
cd "$(dirname "$0")/packages/server"

# --- Trava de segurança: sem banco, NÃO abre ao público ---
if [ "${SKIP_DATABASE:-true}" != "false" ] && [ "${ALLOW_INSECURE_LOCAL:-}" != "1" ]; then
  echo "ERRO: SKIP_DATABASE precisa ser 'false' com MongoDB Atlas configurado." >&2
  echo "Configure MONGODB_SRV=true, MONGODB_HOST, MONGODB_USER, MONGODB_PASSWORD no painel." >&2
  exit 1
fi
if [ "${SKIP_DATABASE:-true}" = "false" ]; then
  for var in MONGODB_HOST MONGODB_USER MONGODB_PASSWORD; do
    if [ -z "${!var:-}" ]; then
      echo "ERRO: $var vazio. Preencha no painel da plataforma (Environment)." >&2
      exit 1
    fi
  done
fi

# Defaults corretos para MongoDB Atlas (SRV):
# - URI mongodb+srv NÃO pode ter porta (driver lança MongoParseError e o
#   processo morre antes de escutar) -> MONGODB_PORT=0 no modo SRV.
# - Usuário do Atlas é criado no banco admin -> authSource=admin.
MONGODB_SRV="${MONGODB_SRV:-true}"
MONGODB_TLS="${MONGODB_TLS:-true}"
if [ "$MONGODB_SRV" = "true" ]; then
  MONGODB_PORT="${MONGODB_PORT:-0}"
  MONGODB_AUTH_SOURCE="${MONGODB_AUTH_SOURCE:-admin}"
else
  MONGODB_PORT="${MONGODB_PORT:-27017}"
  MONGODB_AUTH_SOURCE="${MONGODB_AUTH_SOURCE:-}"
fi
export MONGODB_SRV MONGODB_TLS MONGODB_PORT MONGODB_AUTH_SOURCE

# Sem banco (só teste local): string Mongo precisa ser parseável mesmo sem uso
if [ "${SKIP_DATABASE:-true}" = "true" ]; then
  MONGODB_HOST="${MONGODB_HOST:-127.0.0.1}"
  export MONGODB_HOST
  MONGODB_SRV=false
  MONGODB_TLS=false
  MONGODB_PORT=27017
  export MONGODB_SRV MONGODB_TLS MONGODB_PORT
fi

# .env gerado SEM segredos (senha/tokens vêm do ambiente da plataforma e o
# config.ts faz overlay de process.env sobre este arquivo).
cat > ../../.env <<EOF
NAME='Azaroth'
HOST='0.0.0.0'
PORT=${PORT:-9001}
SSL=false
API_ENABLED=false
HUB_ENABLED=false
SERVER_ID=1
ACCESS_TOKEN=''
HUB_ACCESS_TOKEN=''
CLIENT_REMOTE_HOST='${CLIENT_REMOTE_HOST:-}'
CLIENT_REMOTE_PORT=
SKIP_DATABASE=${SKIP_DATABASE:-false}
ADMIN_USERNAMES='${ADMIN_USERNAMES:-}'
DATABASE='mongodb'
MONGODB_HOST='${MONGODB_HOST:-}'
MONGODB_PORT=${MONGODB_PORT}
MONGODB_USER='${MONGODB_USER:-}'
MONGODB_PASSWORD=''
MONGODB_DATABASE='${MONGODB_DATABASE:-azaroth}'
MONGODB_TLS=${MONGODB_TLS}
MONGODB_SRV=${MONGODB_SRV}
MONGODB_AUTH_SOURCE='${MONGODB_AUTH_SOURCE}'
TUTORIAL_ENABLED=true
OVERWRITE_AUTH=false
DISABLE_REGISTER=false
MAX_PLAYERS=${MAX_PLAYERS:-50}
UPDATE_TIME=300
GVER='0.5.5-beta'
ACCEPT_LICENSE=true
DISCORD_ENABLED=false
DEBUGGING=false
EOF

echo "Azaroth subindo na porta ${PORT:-9001} (skipDatabase=${SKIP_DATABASE:-false}, mongoHost=${MONGODB_HOST:-}, srv=${MONGODB_SRV}, tls=${MONGODB_TLS}, authSource=${MONGODB_AUTH_SOURCE:-padrao}, db=${MONGODB_DATABASE:-azaroth})..."
exec node --max-old-space-size=384 dist/main.js --host 0.0.0.0 --port "${PORT:-9001}"
