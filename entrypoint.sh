#!/usr/bin/env bash
# Azaroth — entrypoint Render/Railway.
# O config.ts do Kaetram lê ../../.env (não lê process.env), então este script
# gera o .env a partir das variáveis da plataforma. Segredos nunca vão para o git.
set -euo pipefail
cd "$(dirname "$0")/packages/server"

# --- Trava de segurança: sem banco, NÃO abre ao público ---
# Sem MongoDB qualquer senha entra e progresso não salva (admin já foi corrigido,
# mas autenticação continua inexistente). Só libera com SKIP_DATABASE=false.
if [ "${SKIP_DATABASE:-true}" != "false" ] && [ "${ALLOW_INSECURE_LOCAL:-}" != "1" ]; then
  echo "ERRO: SKIP_DATABASE precisa ser 'false' com MongoDB Atlas configurado." >&2
  echo "Configure MONGODB_SRV=true, MONGODB_HOST, MONGODB_USER, MONGODB_PASSWORD no painel." >&2
  exit 1
fi
if [ "${SKIP_DATABASE:-true}" = "false" ] && [ -z "${MONGODB_HOST:-}" ]; then
  echo "ERRO: MONGODB_HOST vazio (ex.: cluster0.xxxxx.mongodb.net)." >&2
  exit 1
fi

# Sem banco (só teste local): string Mongo precisa ser parseável mesmo sem uso
if [ "${SKIP_DATABASE:-true}" = "true" ]; then
  MONGODB_HOST="${MONGODB_HOST:-127.0.0.1}"
  MONGODB_SRV=false
  MONGODB_TLS=false
fi

cat > ../../.env <<EOF
NAME='Azaroth'
HOST='0.0.0.0'
PORT=${PORT:-9001}
SSL=false
API_ENABLED=false
HUB_ENABLED=false
SERVER_ID=1
ACCESS_TOKEN='${ACCESS_TOKEN:-}'
HUB_ACCESS_TOKEN='${HUB_ACCESS_TOKEN:-}'
CLIENT_REMOTE_HOST='${CLIENT_REMOTE_HOST:-}'
CLIENT_REMOTE_PORT=
SKIP_DATABASE=${SKIP_DATABASE:-false}
ADMIN_USERNAMES='${ADMIN_USERNAMES:-}'
DATABASE='mongodb'
MONGODB_HOST='${MONGODB_HOST:-}'
MONGODB_PORT=${MONGODB_PORT:-27017}
MONGODB_USER='${MONGODB_USER:-}'
MONGODB_PASSWORD='${MONGODB_PASSWORD:-}'
MONGODB_DATABASE='${MONGODB_DATABASE:-azaroth}'
MONGODB_TLS=${MONGODB_TLS:-true}
MONGODB_SRV=${MONGODB_SRV:-true}
MONGODB_AUTH_SOURCE='${MONGODB_AUTH_SOURCE:-}'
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

echo "Azaroth subindo na porta ${PORT:-9001} (banco: ${SKIP_DATABASE:-false} skip)..."
exec node --max-old-space-size=384 dist/main.js --host 0.0.0.0 --port "${PORT:-9001}"
