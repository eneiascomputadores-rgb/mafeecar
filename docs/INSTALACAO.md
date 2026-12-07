# Instalação

## 1. Banco de dados
1. Crie um banco MySQL/MariaDB e um usuário exclusivo para ele.
2. Importe `backend/schema.sql` pelo phpMyAdmin ou cliente MySQL.
3. Não use o usuário `root` da hospedagem para a aplicação.

## 2. API PHP
1. Envie a pasta `backend/public` para uma pasta pública do domínio, por exemplo `public_html/api`.
2. Mantenha `backend/src` fora da pasta pública, se sua hospedagem permitir. Se não permitir, bloqueie acesso HTTP a `src` e a arquivos `.env`.
3. Copie `backend/.env.example` para `backend/.env` e preencha os valores reais. Nunca publique o `.env`.
4. Configure o document root para `backend/public`, idealmente com HTTPS.
5. Requisitos: PHP 8.1+, extensões PDO MySQL, cURL e OpenSSL.
6. Configure o servidor para encaminhar rotas inexistentes a `index.php` (há `.htaccess` de exemplo).
7. Teste `GET /health`.

## 3. App Android (Flutter)
1. Instale Flutter SDK e Android Studio com Android SDK.
2. No terminal, entre em `android_app`.
3. Execute `flutter pub get`.
4. Abra `lib/config.dart` e substitua `apiBaseUrl` pela URL HTTPS real da API (sem barra final).
5. Conecte um aparelho Android com depuração USB ou inicie um emulador.
6. Execute `flutter run`.
7. Para gerar APK: `flutter build apk --release`. O arquivo costuma ficar em `build/app/outputs/flutter-apk/app-release.apk`.
8. Para publicar na Play Store, gere e guarde uma chave de assinatura própria e siga as regras atuais da Play Console.

## 4. WhatsApp Business Platform (Cloud API)
1. No Meta for Developers, crie um aplicativo e adicione o produto WhatsApp.
2. Configure/associe uma conta WhatsApp Business e um número elegível.
3. Obtenha `WHATSAPP_PHONE_NUMBER_ID`, token de acesso e o identificador de verificação do webhook.
4. Cadastre a URL pública HTTPS `https://seu-dominio/api/whatsapp-webhook.php` como callback e use o mesmo `WHATSAPP_VERIFY_TOKEN` configurado no `.env`.
5. Assine o campo `messages` do webhook.
6. Configure `WHATSAPP_APP_SECRET` para validar a assinatura `X-Hub-Signature-256` dos eventos POST.
7. Use templates aprovados pela Meta quando iniciar conversas fora da janela de atendimento.
8. Teste primeiro com os destinatários de teste disponibilizados no painel Meta.

## 5. Dados de demonstração
Cadastre um usuário pelo app. O cadastro cria a conta no banco. Não há senha padrão.

## 6. Se algo falhar
- `500`: consulte os logs do PHP/servidor; nunca exiba detalhes SQL ao público.
- Erro de conexão: confira host, nome do banco, usuário, senha e permissões.
- App não conecta: confira URL HTTPS, CORS, certificado e se o servidor está acessível externamente.
- WhatsApp não envia: confira token, Phone Number ID, permissões, destinatário no formato internacional e regras de templates/janela de atendimento.
