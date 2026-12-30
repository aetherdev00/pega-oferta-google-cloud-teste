#!/usr/bin/env bash
set -euo pipefail

# Execute no Cloud Shell, dentro do repositorio. Cria recursos cobraveis.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ -f "$HERE/app.tar.gz" ]] || { echo "Arquivo app.tar.gz ausente."; exit 1; }
PROJECT="$(gcloud config get-value project 2>/dev/null)"
ZONE="${ZONA:-us-central1-a}"
if [[ -z "$PROJECT" || "$PROJECT" == "(unset)" ]]; then
  read -r -p "Informe o ID do seu projeto Google Cloud: " PROJECT
fi
[[ "$PROJECT" =~ ^[a-z][a-z0-9-]{4,28}[a-z0-9]$ ]] || { echo "ID de projeto invalido."; exit 1; }
if ! gcloud projects describe "$PROJECT" --format='value(projectId)' >/dev/null 2>&1; then
  echo "Sem acesso ao projeto. Abra o Cloud Shell normal no Console Google Cloud com sua conta e projeto selecionados."
  exit 1
fi
echo "Projeto: $PROJECT | Zona: $ZONE | VM: e2-medium (4 GB)"
echo "A criacao gera custos de VM, disco, IP e trafego. Consulte a calculadora do Google Cloud."
echo "O projeto precisa ter faturamento ativo e permissao para criar VMs e regras de rede."
read -r -p "Digite INSTALAR para autorizar a criacao de recursos pagos: " resposta
[[ "$resposta" == "INSTALAR" ]] || { echo "Cancelado."; exit 0; }
gcloud services enable compute.googleapis.com --project "$PROJECT"
gcloud compute networks describe default --project "$PROJECT" >/dev/null
NAME="pega-oferta-$(date +%s)"
TAG="$NAME"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp "$HERE/app.tar.gz" "$TMP/app.tar.gz"
echo "Criando $NAME. Guarde esse nome para administrar ou excluir os recursos."
gcloud compute instances create "$NAME" --project "$PROJECT" --zone "$ZONE" \
  --machine-type e2-medium --image-family ubuntu-2404-lts-amd64 --image-project ubuntu-os-cloud \
  --boot-disk-size 30GB --tags "$TAG" --no-service-account --no-scopes
echo "VM criada. Configurando acesso web HTTPS."
gcloud compute firewall-rules create "$NAME-web" --project "$PROJECT" --network default \
  --direction INGRESS --allow tcp:80,tcp:443 --target-tags "$TAG" --source-ranges 0.0.0.0/0
IP="$(gcloud compute instances describe "$NAME" --project "$PROJECT" --zone "$ZONE" --format='get(networkInterfaces[0].accessConfigs[0].natIP)')"
[[ "$IP" =~ ^[0-9.]+$ ]] || { echo "Nao foi possivel obter o IP publico."; exit 1; }
HOST="${IP//./-}.sslip.io"
cat > "$TMP/provisionar.sh" <<'PROVISIONAR'
#!/usr/bin/env bash
set -euo pipefail
[[ "$(id -u)" == 0 ]] || { echo "Execute como root."; exit 1; }
ARCHIVE="${1:?Informe o arquivo}"; HOST="${2:?Informe o host}"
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
SENHA="$(openssl rand -hex 18)"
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
printf "\nAcesso inicial ao painel: usuario cliente\nSenha de acesso: %s\nGuarde esta senha em local seguro.\n" "$SENHA"

PROVISIONAR
echo "Enviando o projeto para a VM."
gcloud compute scp "$TMP/app.tar.gz" "$TMP/provisionar.sh" "$NAME":~/ \
  --project "$PROJECT" --zone "$ZONE" --quiet
gcloud compute ssh "$NAME" --project "$PROJECT" --zone "$ZONE" --quiet \
  --command "sudo bash ~/provisionar.sh ~/app.tar.gz '$HOST'"
echo "Confira o painel em https://$HOST/instalar"
echo "O certificado HTTPS pode levar alguns minutos para ficar pronto."
echo "Se a instalacao falhar, confira a VM $NAME e a regra $NAME-web para evitar custos."
