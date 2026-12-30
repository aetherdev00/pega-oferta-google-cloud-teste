# Instalação permanente no Google Cloud

Este projeto usa Infrastructure Manager (Infra Manager) e Terraform. A configuração cria uma VM e rede próprias, IP público estático e libera somente HTTP/HTTPS. Não usa Cloud Shell para manter o aplicativo ligado.

## Antes de instalar

Selecione um projeto Google Cloud com faturamento ativo. Ative Infrastructure Manager, Compute Engine e Cloud Build quando solicitado. A implantação requer uma conta de serviço do projeto com permissões para criar VM, rede, sub-rede, IP e firewall. Consulte https://docs.cloud.google.com/infrastructure-manager/docs/configure-service-account para as permissões. A conta que implanta precisa poder usar essa conta de serviço. A implantação pode gerar custos de infraestrutura e de build.

## Pelo console

1. Abra https://console.cloud.google.com/infra-manager/deployments
2. Escolha Criar implantação. Selecione o projeto, uma região e uma conta de serviço autorizada.
3. Escolha Git como origem, URL https://github.com/aetherdev00/pega-oferta-google-cloud-teste e referência main. Deixe o diretório vazio.
4. Em detalhes do Terraform, informe a chave project_id com o ID do seu projeto. A zona padrão é us-central1-a. Revise os custos e crie a implantação.
5. Depois de a VM terminar a instalação, abra Compute Engine > Instâncias de VM e encontre a VM pega-oferta-*. Nos detalhes, em Metadados personalizados, copie pega-painel-senha. Use o IP externo no endereço https://IP-COM-HIFENS.sslip.io/instalar (troque os pontos do IP por hífens). Usuário cliente. Guarde a senha em local privado. A inicialização pode levar vários minutos.
6. No painel, vincule WhatsApp, configure as credenciais disponíveis dos programas de afiliados e escolha o intervalo. Confira uma publicação em um grupo de teste antes de ativar.

A senha fica nos metadados da VM e no estado do Terraform, acessíveis a usuários com as permissões correspondentes. Restrinja o acesso ao projeto. O WhatsApp usa integração não oficial e pode perder a sessão. A busca e a comissão dependem das APIs e da aprovação dos programas de afiliados. Cupons não estão garantidos.

Para parar a cobrança, exclua a implantação no Infra Manager e confira se VM, disco e IP foram removidos. O painel precisa de manutenção e backup.
