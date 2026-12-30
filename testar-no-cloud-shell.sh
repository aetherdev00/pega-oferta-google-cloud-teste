#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ -f "$HERE/app.tar.gz" ]] || { echo "Arquivo app.tar.gz ausente."; exit 1; }
[[ -n "${CLOUD_SHELL:-}" || -d /google/devshell ]] || { echo "Execute este teste no Google Cloud Shell."; exit 1; }
WORK="$(mktemp -d /tmp/pega-oferta-teste-XXXXXX)"
echo "Teste temporario em $WORK. Nao cria VM nem habilita faturamento."
cd "$WORK"
curl -fsSLO https://nodejs.org/dist/latest-v22.x/SHASUMS256.txt
NODEFILE="$(awk '/node-v[0-9.]+-linux-x64.tar.xz$/ {print $2; exit}' SHASUMS256.txt)"
[[ -n "$NODEFILE" ]] || { echo "Node 22 indisponivel."; exit 1; }
curl -fsSLO "https://nodejs.org/dist/latest-v22.x/$NODEFILE"
grep "  $NODEFILE$" SHASUMS256.txt | sha256sum -c -
mkdir node app
tar -xJf "$NODEFILE" -C node --strip-components=1
tar -xzf "$HERE/app.tar.gz" -C app
export PATH="$WORK/node/bin:$PATH"
export PEGA_DADOS_DIR="$WORK/dados" PEGA_CLOUD_SHELL_PREVIA=1 PORT=8080
cd app
npm ci --include=dev
(cd servicos/whatsapp && npm ci --include=dev)
npm run build
echo "Abra a Previa da Web na porta 8080. O modo teste inicia ativo."
echo "Para encerrar, pressione Ctrl+C. O ambiente e temporario."
npm run tudo
