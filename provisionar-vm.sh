#!/usr/bin/env bash
set -euo pipefail
[[ "$(id -u)" == 0 ]] || { echo "Execute como root."; exit 1; }
ARCHIVE="${1:?Informe o arquivo}"; HOST="${2:?Informe o host}"; SENHA="${3:?Informe a senha}"
[[ "$HOST" =~ ^[0-9-]+\.sslip\.io$ ]] || { echo "Host invalido."; exit 1; }
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y ca-certificates curl xz-utils caddy
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"
curl -fsSLO https://nodejs.org/dist/latest-v22.x/SHASUMS256.txt
NODEFILE="$(awk '/node-v[0-9.]+-linux-x64.tar.xz$/ {print $2; exit}' SHASUMS256.txt)"
[[ -n "$NODEFILE" ]]
curl -fsSLO "https://nodejs.org/dist/latest-v22.x/$NODEFILE"
grep "  $NODEFILE$" SHASUMS256.txt | sha256sum -c -
mkdir -p /opt/node22
tar -xJf "$NODEFILE" -C /opt/node22 --strip-components=1
ln -sf /opt/node22/bin/node /usr/local/bin/node
ln -sf /opt/node22/bin/npm /usr/local/bin/npm
# Chrome oficial para a leitura opcional de paginas do Mercado Livre.
curl -fsSL https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o chrome.deb
apt-get install -y ./chrome.deb
id pegaoferta >/dev/null 2>&1 || useradd --system --create-home --home-dir /var/lib/pegaoferta --shell /usr/sbin/nologin pegaoferta
mkdir -p /opt/pega-oferta
tar -xzf "$ARCHIVE" -C /opt/pega-oferta
chown -R pegaoferta:pegaoferta /opt/pega-oferta
cat > /opt/pega-oferta/.env <<ENV
NEXT_PUBLIC_APP_URL=https://$HOST
PEGA_HOSTS_PERMITIDOS=$HOST
PEGA_DADOS_DIR=/var/lib/pegaoferta/dados
PEGA_ML_HEADLESS=1
PEGA_FUSO=America/Sao_Paulo
ENV
chown pegaoferta:pegaoferta /opt/pega-oferta/.env
chmod 600 /opt/pega-oferta/.env
sudo -u pegaoferta env PATH="/opt/node22/bin:/usr/bin:/bin" HOME=/var/lib/pegaoferta bash -c '
  set -e
  cd /opt/pega-oferta
  npm ci --include=dev
  (cd servicos/whatsapp && npm ci --include=dev)
  npm run build
'
cat > /etc/systemd/system/pega-oferta.service <<'UNIT'
[Unit]
Description=Pega Oferta
After=network-online.target
Wants=network-online.target
[Service]
Type=simple
User=pegaoferta
WorkingDirectory=/opt/pega-oferta
Environment=PATH=/opt/node22/bin:/usr/bin:/bin
Environment=HOME=/var/lib/pegaoferta
Environment=NODE_ENV=production
EnvironmentFile=/opt/pega-oferta/.env
ExecStart=/opt/node22/bin/node scripts/tudo.mjs
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
UNIT
[[ "$SENHA" =~ ^[a-z0-9]{36}$ ]] || exit 1
HASH="$(caddy hash-password --plaintext "$SENHA")"
cat > /etc/caddy/Caddyfile <<CADDY
$HOST {
  basicauth {
    cliente $HASH
  }
  reverse_proxy 127.0.0.1:3000
}
CADDY
systemctl daemon-reload
systemctl enable --now pega-oferta
caddy validate --config /etc/caddy/Caddyfile
systemctl enable --now caddy
systemctl reload caddy

