# Meu Assistente — finanças pessoais + Mafeecar Auto Mecânica

Projeto inicial funcional de referência com:
- Aplicativo Android em Flutter (português).
- API PHP + MySQL/MariaDB.
- Lançamentos financeiros pessoais e da oficina.
- Cadastro básico de clientes e ordens de serviço.
- Estrutura de integração oficial com WhatsApp Business Platform (Cloud API): envio de mensagens e webhook.
- Configurações e segredos fora do código-fonte.

## Importante
Este pacote contém o código-fonte de um MVP inicial, não um APK já compilado nem uma integração WhatsApp já ativada. Para gerar o APK é necessário instalar Flutter/Android SDK e compilar. Para WhatsApp automático, você precisa de uma conta Meta Business, um número elegível, um App Meta, Phone Number ID, token e webhook HTTPS público verificado. Mensagens iniciadas pela empresa fora da janela de atendimento exigem modelos aprovados pela Meta. Não use automação não oficial do WhatsApp.

## Estrutura
- `android_app/`: projeto Flutter (código-fonte da interface).
- `backend/`: API PHP, webhook WhatsApp e SQL.
- `docs/INSTALACAO.md`: instalação e configuração detalhadas.
- `docs/SEGURANCA.md`: checklist de segurança antes de colocar em produção.

## Recursos do MVP
- Login/cadastro por e-mail e senha.
- Painel de resumo.
- Registrar entradas e saídas pessoais ou da oficina.
- Clientes e ordens de serviço simples.
- API autenticada por token de sessão opaco armazenado em hash no banco.
- Webhook de verificação e recebimento de eventos WhatsApp.
- Envio de texto via WhatsApp Cloud API.

## Limitações a completar antes de uso comercial
- Recuperação de senha, permissões por usuário/empresa, auditoria, exportação PDF, anexos/fotos, sincronização offline e testes automatizados ainda precisam ser implementados.
- O webhook registra eventos recebidos, mas não executa comandos financeiros automaticamente. Adicione regras explícitas e confirmação do usuário antes de criar lançamentos via WhatsApp.
- Faça backup e teste em ambiente separado antes de migrar dados reais.
