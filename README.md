# Pega Oferta · teste Google Cloud

Versão experimental para testar coleta de ofertas e publicação em grupos autorizados.

[![Abrir no Cloud Shell](https://gstatic.com/cloudssh/images/open-btn.png)](https://shell.cloud.google.com/cloudshell/editor?cloudshell_git_repo=https%3A%2F%2Fgithub.com%2Faetherdev00%2Fpega-oferta-google-cloud-teste.git&cloudshell_git_branch=main)

## Guia de instalação

[Abrir guia no Google Cloud](https://ssh.cloud.google.com/cloudshell/open?cloudshell_git_repo=https%3A%2F%2Fgithub.com%2Faetherdev00%2Fpega-oferta-google-cloud-teste.git&cloudshell_git_branch=main&cloudshell_tutorial=tutorial.md)

## Testar sem criar uma VPS

1. Abra o botão Cloud Shell acima.
2. No terminal, execute `bash testar-no-cloud-shell.sh`.
3. Quando aparecer a mensagem de prévia, abra **Prévia da Web** na porta 8080.
4. O ambiente é temporário e está sujeito às cotas do Cloud Shell. O teste não cria uma VM paga. Encerre com Ctrl+C.

## Instalação em VM paga

1. Abra o Cloud Shell pelo botão acima e selecione seu projeto Google Cloud.
2. Confira o faturamento e o custo estimado de uma VM e2-medium, disco, IP e tráfego. A instalação cria recursos pagos. Não existe garantia de gratuidade.
3. No terminal do Cloud Shell, dentro da pasta do repositório, execute `bash instalar-google-cloud.sh`.
4. O instalador mostra o projeto e pede que você digite INSTALAR para criar os recursos. Ao terminar, mostra o endereço HTTPS e o acesso inicial ao painel.
5. No painel, vincule o WhatsApp pelo QR Code, configure a conta de afiliada e a API da Shopee, configure a etiqueta do Mercado Livre e selecione o grupo. A busca do Mercado Livre pode exigir token de aplicativo autorizado, configurado como PEGA_ML_ACCESS_TOKEN no serviço. Links do Mercado Livre ficam bloqueados até você confirmar, no detalhe da oferta, o link longo gerado no painel oficial da sua conta. A geração automática de links de afiliado do Mercado Livre ainda não está integrada.
6. Confira uma oferta de cada loja, o link no painel oficial de afiliados e a prévia. O modo teste começa ativo. Só habilite envios ao grupo depois de verificar.

## Limitações

A integração WhatsApp usa Baileys, que é não oficial e pode sofrer desconexões ou bloqueios. Use apenas grupos em que você tenha autorização. A busca direta das APIs não fornece códigos de cupom neste projeto. Os cupons são coletados de outras fontes quando disponíveis. Cupons dependem das fontes, disponibilidade e elegibilidade. A comissão depende da atribuição e das regras de cada plataforma. O token do Mercado Livre pode expirar. A implantação em VM e as contas reais ainda precisam de validação.

Para interromper custos, consulte no console do Google Cloud a VM criada pelo instalador e seus discos e endereços IP associados. Confira também a regra de firewall criada para ela.

## Código

O código completo está em `app.tar.gz`. Extraia com `tar -xzf app.tar.gz`. A licença original está em LICENSE. O arquivo contém o modelo de publicação e a skill em .agents/skills/publicacao-ofertas. O pacote não inclui credenciais de clientes.
