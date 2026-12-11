# Segurança e credenciais

Este repositório **não contém nenhuma chave, token ou dado pessoal**. Esta página explica como manter assim.

## Onde cada segredo fica

| Segredo | Onde fica | Vai para o Git? |
|---|---|---|
| Chaves da Anthropic e OpenAI, token do Telegram, OAuth do Google | Dentro do n8n (criptografadas em `n8n_data/`) | ❌ Nunca |
| Chave de criptografia do n8n | `.env` | ❌ Nunca |
| Token do ngrok | Configuração do ngrok no seu usuário (`ngrok config add-authtoken`) | ❌ Nunca |
| Domínio do ngrok | `.env` | ❌ Nunca |
| ID da planilha e seu chat_id | Preenchidos direto no n8n | ❌ Nunca |
| Workflow, prompts, docs | Repositório | ✅ Sim |

O `.gitignore` já bloqueia `.env`, `n8n_data/`, arquivos `credenciais*`, bancos `.sqlite` e a pasta do ngrok.

## Ao exportar uma nova versão do workflow

O n8n **não exporta as chaves**, mas o JSON exportado contém dados pessoais:

- ID da planilha (`documentId`)
- seu `chat_id` no nó de notificação
- IDs internos das credenciais e `webhookId`

Antes de commitar, troque esses valores pelos marcadores (`COLE_AQUI_O_ID_DA_SUA_PLANILHA`, `SEU_CHAT_ID_PESSOAL`) e confira:

```powershell
git diff --cached | Select-String -Pattern "sk-ant|sk-proj|AAH|AAE|AAF|AAG|GOCSPX|ngrok-free|docs.google.com/spreadsheets/d/[A-Za-z0-9_-]{20,}"
```

Se não aparecer nada, pode commitar.

## Se uma chave vazar

Apagar o arquivo **não resolve**: ela continua no histórico do Git e robôs varrem o GitHub em minutos.

1. **Revogue e gere uma nova** chave no serviço (Anthropic, OpenAI, BotFather `/revoke`, Google Cloud).
2. Atualize a credencial no n8n.
3. Só depois limpe o histórico, se necessário.
