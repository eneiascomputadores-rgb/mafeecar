# Checklist de segurança

- HTTPS obrigatório em produção.
- Segredos somente em variáveis de ambiente; nunca dentro do app Android.
- Tokens de sessão aleatórios, armazenados como hash no banco e expirados.
- Senhas armazenadas com `password_hash`.
- Limite de requisições no login e webhook no servidor/proxy.
- Faça backup criptografado do banco e teste restauração.
- Crie política de privacidade e aviso de tratamento de dados conforme LGPD.
- Configure autenticação de dois fatores para Meta Business e hospedagem.
- Restrinja acesso ao painel de hospedagem e rotacione tokens se houver vazamento.
- Não registre tokens, senhas ou conteúdo sensível em logs.
- O exemplo é um MVP e precisa de revisão profissional de segurança antes de receber dados reais.
