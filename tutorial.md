# Instalar Pega Oferta

Este guia instala uma VM no seu projeto Google Cloud. A VM, o disco, o IP e a rede podem gerar cobrança. Confira os preços e o faturamento antes de autorizar.

## 1. Confira seu projeto

Selecione seu projeto no Google Cloud e habilite o faturamento se quiser criar a VM. Use uma conta com permissão para criar máquinas e regras de rede.

Se o Cloud Shell aberto pelo link não tiver acesso à sua conta Google, abra o [Console Google Cloud](https://console.cloud.google.com/), selecione o projeto e ative o Cloud Shell pelo ícone de terminal. No terminal normal, copie e execute:

```sh
git clone https://github.com/aetherdev00/pega-oferta-google-cloud-teste.git
```

```sh
cd pega-oferta-google-cloud-teste
```

## 2. Instale na sua VM

Copie o comando abaixo para o terminal e execute. Confira o projeto e os custos apresentados. Digite INSTALAR apenas se quiser criar os recursos pagos.

```sh
bash instalar-google-cloud.sh
```

Ao terminar, guarde o endereço HTTPS e a senha inicial exibidos no terminal. Abra o endereço e entre no painel.

## 3. Configure as contas no painel

Crie seu acesso. Em WhatsApp, gere o QR Code e leia com o WhatsApp em Dispositivos conectados. Escolha o grupo em que você tem permissão para publicar.

Em Afiliados, abra os portais do Mercado Livre e da Shopee com suas próprias contas. Na Shopee, configure AppID e Secret da Open API. No Mercado Livre, configure a etiqueta e confirme os links gerados no painel oficial para cada oferta. A busca do Mercado Livre pode exigir autorização adicional.

## 4. Escolha a frequência

Na etapa Frequência, selecione o grupo e os minutos entre rodadas. Prepare o envio automático e confira uma prévia com foto, preço, cupom disponível e link. Após validar, libere os envios reais em Horário e limites. O modo teste começa ligado.

A integração de WhatsApp é não oficial e pode desconectar ou sofrer bloqueios. A validade dos cupons e das comissões depende das plataformas.
